-- crash.lua: stop at the first write to #0000-#00FF or opcode fetch outside the code (after S_FROM)
local function env(n, d) local v = os.getenv(n); if v == nil or v == "" then return d end; return v end
local CPU = manager.machine.devices[":maincpu"]
local MEM = CPU.spaces["program"]
local NK = manager.machine.natkeyboard
local FROM, MAXF = tonumber(env("S_FROM", "450")), tonumber(env("S_FRAMES", "900"))
local CEND = tonumber(env("S_CEND", "8000"), 16)
local KEYFIELD = {}
for row = 0, 9 do
  local port = manager.machine.ioport.ports[string.format(":kbrow.%d", row)]
  if port then for name, f in pairs(port.fields) do for bit = 0, 7 do if f.mask == (1 << bit) then KEYFIELD[row * 8 + bit] = f end end end end
end
local SCHED = {}
for a, b, k in env("S_KEYS", ""):gmatch("(%d+)-(%d+):(%d+)") do SCHED[#SCHED + 1] = { tonumber(a), tonumber(b), tonumber(k) } end
local F = 0
local out = io.open(env("S_OUT", "crash.txt"), "w")
local hist = {}
local function regs()
  local s = ""
  for _, r in ipairs({"PC","SP","AF","BC","DE","HL","IX","IY","AF2","BC2","DE2","HL2"}) do s = s .. string.format("%s=%04X ", r, CPU.state[r].value) end
  return s
end
local done = false
local function report(why)
  if done then return end
  done = true
  out:write(string.format("frame %d: %s\n%s\n", F, why, regs()))
  local sp = CPU.state["SP"].value
  local st = "stack:"
  for i = 0, 15 do st = st .. string.format(" %04X", MEM:read_u16(sp + 2 * i)) end
  out:write(st .. "\n")
  for n, a in os.getenv("S_DUMP"):gmatch("([%w_]+)=(%x+)") do
    a = tonumber(a, 16)
    local t = n .. string.format(" %04X:", a)
    for i = 0, 15 do t = t .. string.format(" %02X", MEM:read_u8(a + i)) end
    out:write(t .. "\n")
  end
  local ss = MEM:read_u16(tonumber(os.getenv("S_SAVESP"), 16))
  local t = string.format("caller stack %04X:", ss)
  for i = 0, 11 do t = t .. string.format(" %04X", MEM:read_u16(ss + 2 * i)) end
  out:write(t .. "\nPC history (frames):\n")
  for _, h in ipairs(hist) do out:write(h .. "\n") end
  local f = io.open(os.getenv("S_OUT") .. ".bin", "wb")
  for a = 0, 0xFFFF do f:write(string.char(MEM:read_u8(a))) end
  f:close()
  out:flush()
  manager.machine:exit()
end
local TA, TB = tonumber(os.getenv("S_TAB"), 16), tonumber(os.getenv("S_CEND"), 16) - 1
T4 = MEM:install_write_tap(TA, TB, "tab", function(o, d, m)
  if F >= FROM then local pc = CPU.state["PC"].value; if pc >= TA and pc <= TB or not (pc >= 0x200 and pc < TA) then report(string.format("write %02X to table %04X", d, o)) end end end)
T1 = MEM:install_write_tap(0x0000, 0x00FF, "low", function(o, d, m) if F >= FROM then report(string.format("write %02X to %04X", d, o)) end end)
T2 = MEM:install_read_tap(CEND, 0x7FFF, "data", function(o, d, m) if F >= FROM and CPU.state["PC"].value == o then report(string.format("executing data at %04X", o)) end return d end)
T3 = MEM:install_read_tap(0x8000, 0xFFFF, "scr", function(o, d, m) if F >= FROM and CPU.state["PC"].value == o then report(string.format("executing screen at %04X", o)) end return d end)
FN = emu.add_machine_frame_notifier(function()
  F = F + 1
  if F == 60 then NK:post_coded('RUN"SIEGE.GAM{ENTER}') end
  for _, s in ipairs(SCHED) do local f = KEYFIELD[s[3]]; if f then if F == s[1] then f:set_value(1) elseif F == s[2] then f:set_value(0) end end end
  if F >= FROM then hist[#hist + 1] = string.format("%d %s", F, regs()); if #hist > 12 then table.remove(hist, 1) end end
  if F >= MAXF then report("no crash") end
end)
