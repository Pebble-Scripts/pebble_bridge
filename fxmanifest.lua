fx_version "cerulean"
game "gta5"
lua54 "yes"

name "pebble_bridge"
author "Pebble Scripts"
description "Shared framework, inventory, target and service bridge for Pebble Scripts resources"
version "1.2.1"

files {
    "init.lua",
    "config.lua",
    "modules/**/*.lua",
}

escrow_ignore {
    "init.lua",
    "types.lua",
    "config.lua",
    "modules/**/*.lua",
}
