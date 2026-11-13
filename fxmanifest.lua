fx_version "cerulean"
game "gta5"
lua54 "yes"

name "pebble_bridge"
author "Pebble Scripts"
description "Shared framework, inventory and target bridge for Pebble Scripts resources"
version "1.0.0"

files {
    "init.lua",
    "config.lua",
    "modules/**/*.lua",
}

escrow_ignore {
    "init.lua",
    "config.lua",
    "modules/**/*.lua",
}
