local function sorted(t)
    local names = {}
    for name in pairs(t or {}) do names[#names + 1] = name end
    table.sort(names)
    return names
end

LootSettings(LootData.settings or {})
for _, name in ipairs(sorted(LootData.probTemplates)) do LootProbTemplate(name, LootData.probTemplates[name]) end
for _, name in ipairs(sorted(LootData.qualityTemplates)) do LootQualityTemplate(name, LootData.qualityTemplates[name]) end
for _, name in ipairs(sorted(LootData.groups)) do LootGroup(name, LootData.groups[name]) end
for _, name in ipairs(sorted(LootData.containers)) do LootContainer(name, LootData.containers[name]) end
