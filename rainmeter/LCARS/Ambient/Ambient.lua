-- Ambient grid: random readouts that change every 2-5 s each, drawn as one String meter per column.
-- ponytail: one Lua measure instead of a Calc measure and a meter per cell (the grid fills the panel: ~170 cells).
local cols = {
  { meter = 'Col1', max = 99 },
  { meter = 'Col2', max = 9999 },
  { meter = 'Col3', max = 999 },
  { meter = 'Col4', max = 99999 },
  { meter = 'Col5', max = 999 },
  { meter = 'Col6', max = 9999 },
}
local rows, block, cells

local function fresh(max)
  return { v = math.random(0, max), t = math.random(2, 5) }
end

function Initialize()
  math.randomseed(os.time())
  rows = SELF:GetNumberOption('Rows', 28)
  block = SELF:GetNumberOption('Block', 4)
  cells = {}
  for c = 1, #cols do
    cells[c] = {}
    for r = 1, rows do cells[c][r] = fresh(cols[c].max) end
  end
end

function Update()
  for c = 1, #cols do
    local lines = {}
    for r = 1, rows do
      local cell = cells[c][r]
      cell.t = cell.t - 1
      if cell.t <= 0 then cells[c][r] = fresh(cols[c].max) end
      lines[#lines + 1] = tostring(cells[c][r].v)
      if r % block == 0 and r < rows then lines[#lines + 1] = '' end
    end
    SKIN:Bang('!SetOption', cols[c].meter, 'Text', table.concat(lines, '\n'))
  end
  return 0
end
