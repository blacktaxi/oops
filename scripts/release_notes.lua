#!/usr/bin/env lua
-- Print the CHANGELOG.md section for one version, for use as GitHub release notes.
-- Exits with an error if the changelog has no section for that version.
--
-- Usage: lua scripts/release_notes.lua <version> [changelog path]
local version = arg[1]
local path = arg[2] or 'CHANGELOG.md'

if not version or version == '' then
  io.stderr:write('Usage: lua scripts/release_notes.lua <version> [changelog path]\n')
  os.exit(2)
end

local file = io.open(path, 'r')
if not file then
  io.stderr:write("❌ Can't open " .. path .. '\n')
  os.exit(1)
end

local found = false
local in_section = false
local body = {}
local link

for line in file:lines() do
  -- Version headings look like `## [0.2.1] - 2026-11-28`.
  local heading = line:match('^## %[(.-)%]')
  if heading then
    in_section = (heading == version)
    found = found or in_section
  elseif in_section then
    body[#body + 1] = line
  end
  -- Link references at the bottom look like `[0.2.1]: https://...`.
  local ref, url = line:match('^%[(.-)%]:%s*(%S+)')
  if ref == version then
    link = url
  end
end
file:close()

if not found then
  io.stderr:write('❌ ' .. path .. ' has no section for version ' .. version .. '\n')
  os.exit(1)
end

-- Drop the link reference block if this was the last section, then trim blank lines.
while #body > 0 and (body[#body]:match('^%s*$') or body[#body]:match('^%[.-%]:')) do
  body[#body] = nil
end
while #body > 0 and body[1]:match('^%s*$') do
  table.remove(body, 1)
end

if #body == 0 then
  io.stderr:write('❌ The ' .. version .. ' section in ' .. path .. ' is empty\n')
  os.exit(1)
end

print(table.concat(body, '\n'))
-- Only compare links are useful here; the first release links to its own tag page.
if link and link:find('/compare/', 1, true) then
  print('\n**Full changelog:** ' .. link)
end
