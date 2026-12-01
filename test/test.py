"""External-pin regression for Cocotb 2.x; works with RTL or functional netlist."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer

@cocotb.test()
async def test_motion_tracker(dut):
    dut.clk.value = 0
    dut.rst_n.value = 0
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    cocotb.start_soon(Clock(dut.clk, 100, unit="ns").start())
    ui = 0
    async def ticks(n):
        for _ in range(n):
            await RisingEdge(dut.clk)
            await Timer(20, unit="ns")
    async def update(mask, data):
        nonlocal ui
        await FallingEdge(dut.clk)
        ui = (ui & ~mask) | (data & mask)
        dut.ui_in.value = ui
    async def ab(state, n=8):
        await update(3, ((state >> 1) & 1) | ((state & 1) << 1))
        await ticks(n)
    async def wr(addr, data):
        await update(0x7c, (addr << 2) | 0x40)
        dut.uio_in.value = data
        await ticks(1)
        await update(0x40, 0)
    async def rd(addr):
        await update(0x3c, addr << 2)
        await Timer(20, unit="ns")
        return int(dut.uo_out.value)
    async def snap():
        await update(0x80, 0x80)
        await ticks(1)
        await update(0x80, 0)
    async def read16(addr):
        await snap()
        lo = await rd(addr)
        hi = await rd(addr+1)
        return lo | hi << 8
    async def setup(mode, filt=1, window=1000):
        await wr(0,0); await ab(0,5); await wr(4,3); await wr(1,filt)
        await wr(2,window & 255); await wr(3,window >> 8)
        await wr(0,(mode << 1)|1); await ticks(20)
    async def cycle(reverse=False):
        for s in ([2,3,1,0] if reverse else [1,3,2,0]):
            await ab(s)
    async def pos(expected):
        actual = await read16(5)
        assert actual == expected, f"position: expected {expected:#06x}, got {actual:#06x}"
    await ticks(5)
    assert int(dut.uo_out.value)==0 and int(dut.uio_oe.value)==0 and int(dut.uio_out.value)==0
    await FallingEdge(dut.clk); dut.rst_n.value=1; await ticks(4)
    assert await rd(0)==4
    for mode, count in [(0,1),(1,2),(2,4)]:
        await setup(mode); await pos(0); await cycle(); await pos(count)
        await snap(); assert (await rd(9)) & 2
        await cycle(True); await pos(0)
        await snap(); assert not ((await rd(9)) & 2)
    await cycle(True); await pos(0xfffc); await cycle(); await pos(0)
    await ab(3); await pos(0); await snap(); assert (await rd(9)) & 4
    await ab(2); await pos(1)
    await setup(2,4); await ab(1,1); await ab(0,12); await pos(0)
    await ab(1,4); await ab(3,12); await pos(2)
    await wr(1,1); assert await rd(1)==4
    await wr(0,1); assert await rd(0)==5
    await wr(0,0); await ab(0,15); await pos(2)
    await wr(4,3); await pos(0); await snap(); assert not ((await rd(9)) & 4)
    await setup(2); await snap(); await cycle(); assert await rd(5)==0; await pos(4)
    await setup(0,1,128); await cycle(); await ticks(85)
    assert await read16(7)==4
    await ticks(128); assert await read16(7)==0
    await snap(); assert (await rd(9)) & 8
    await FallingEdge(dut.clk); dut.ena.value=0; await ticks(5); assert int(dut.uo_out.value)==0
    await ab(3,8); await FallingEdge(dut.clk); dut.ena.value=1
    await wr(0,0); await wr(4,3); await wr(0,5); await ticks(20); await pos(0)
    await FallingEdge(dut.clk); dut.rst_n.value=0; await ticks(3); assert int(dut.uo_out.value)==0
    dut._log.info("ALL MOTION TRACKER PIN-LEVEL CHECKS PASSED")
