---@meta
---LuaLS definitions for every pebble_bridge interface. Not loaded at runtime.

---@alias NotifyType "inform"|"success"|"error"|"warning"
---@alias MoneyAccount "cash"|"bank"

---@class BridgeJob
---@field name string
---@field label string
---@field grade integer
---@field gradeLabel string
---@field onDuty boolean
---@field isBoss boolean

---@class BridgeGang
---@field name string
---@field label string
---@field grade integer
---@field gradeLabel string
---@field isBoss boolean

---@class UsableItem
---@field name string
---@field slot? integer
---@field metadata? table

---@class FrameworkBridge Server.
---@field getIdentifier fun(src: number): string?
---@field getSourceByIdentifier fun(identifier: string): number?
---@field getName fun(src: number): string
---@field hasGroup fun(src: number, group: string): boolean
---@field notify fun(src: number, message: string, notifyType: NotifyType) Shortcut for Notify.notify.
---@field getMoney fun(src: number, account: MoneyAccount): number
---@field addMoney fun(src: number, account: MoneyAccount, amount: number, reason?: string): boolean
---@field removeMoney fun(src: number, account: MoneyAccount, amount: number, reason?: string): boolean
---@field getJob fun(src: number): BridgeJob?
---@field getGang fun(src: number): BridgeGang? Always nil on ESX and standalone.
---@field hasJob fun(src: number, jobs: string|string[], minGrade?: integer): boolean
---@field hasJobOnDuty fun(src: number, jobs: string|string[], minGrade?: integer): boolean
---@field hasGang fun(src: number, gangs: string|string[], minGrade?: integer): boolean
---@field getPlayersWithJob fun(jobs: string|string[]): number[]
---@field getPlayersOnDuty fun(jobs: string|string[]): number[]
---@field getMetadata fun(src: number, key: string): any
---@field setMetadata fun(src: number, key: string, value: any)
---@field registerUsableItem fun(name: string, callback: fun(src: number, item: UsableItem))
---@field onPlayerLoaded fun(callback: fun(src: number))
---@field onPlayerUnloaded fun(callback: fun(src: number))

---@class ClientFrameworkBridge
---@field onPlayerLoaded fun(callback: fun())
---@field onPlayerUnloaded fun(callback: fun())
---@field onJobChanged fun(callback: fun(job: BridgeJob))
---@field isPlayerLoaded fun(): boolean
---@field canInteract fun(): boolean
---@field getIdentifier fun(): string?
---@field getJob fun(): BridgeJob?
---@field getGang fun(): BridgeGang?
---@field hasJob fun(jobs: string|string[], minGrade?: integer): boolean
---@field hasJobOnDuty fun(jobs: string|string[], minGrade?: integer): boolean

---@class LootItem
---@field name string
---@field count integer
---@field metadata? table
---@field rarity? string FIXED, COMMON, UNCOMMON, RARE, EPIC or LEGENDARY; only the loot window reads it.

---@class SlotItem
---@field name string
---@field count integer
---@field slot integer
---@field metadata table

---@class ItemInfo
---@field name string
---@field label string
---@field weight number Grams.
---@field image? string NUI-loadable url.

---@class TempStashOptions
---@field label string
---@field slots integer
---@field maxWeight number Grams.
---@field items LootItem[]

---@class InventoryBridge
---@field getItem fun(name: string): ItemInfo?
---@field getAllItems fun(): table<string, ItemInfo>
---@field count fun(src: number, name: string, metadata?: table): integer
---@field hasItem fun(src: number, name: string, count?: integer): boolean
---@field canCarry fun(src: number, name: string, count: integer, metadata?: table): boolean True when the inventory can't tell.
---@field addItem fun(inventory: number|string, name: string, count: integer, metadata?: table): boolean
---@field removeItem fun(inventory: number|string, name: string, count: integer, slot?: integer): boolean
---@field getPlayerItems fun(src: number): SlotItem[]
---@field getItemBySlot fun(src: number, slot: integer): SlotItem?
---@field setItemMetadata fun(src: number, slot: integer, metadata: table): boolean
---@field createTempStash fun(options: TempStashOptions): string
---@field openStash fun(src: number, stashId: string)
---@field closeStash fun(src: number)
---@field getStashItems fun(stashId: string): LootItem[]
---@field deleteStash fun(stashId: string)
---@field onStashEmptied fun(stashId: string, callback: fun())
---@field removeStashWatcher fun(stashId: string)
---@field usesLootWindow? boolean True when stashes open in the consumer's own loot window.

---@class TargetOption
---@field name string
---@field label string
---@field icon? string Font Awesome icon name without prefix, e.g. "box-open".
---@field distance number
---@field canInteract? fun(entity: integer): boolean
---@field onSelect fun(entity: integer)

---@class TargetBox
---@field coords vector3
---@field length number
---@field width number
---@field heading number
---@field minZ number
---@field maxZ number

---@class TargetSphere
---@field coords vector3
---@field radius number

---@class TargetBridge
---@field addLocalEntity fun(entity: integer, options: TargetOption[])
---@field removeLocalEntity fun(entity: integer, names: string[])
---@field addModels fun(models: integer[], options: TargetOption[])
---@field removeModels fun(models: integer[], names: string[])
---@field addGlobalPed fun(options: TargetOption[])
---@field removeGlobalPed fun(names: string[])
---@field addGlobalPlayer fun(options: TargetOption[])
---@field removeGlobalPlayer fun(names: string[])
---@field addGlobalVehicle fun(options: TargetOption[])
---@field removeGlobalVehicle fun(names: string[])
---@field addBox fun(id: string, box: TargetBox, options: TargetOption[])
---@field addSphere fun(id: string, sphere: TargetSphere, options: TargetOption[])
---@field removeBox fun(id: string) Removes a box or sphere zone.

---@class DispatchBlip
---@field sprite integer
---@field colour integer
---@field scale? number
---@field text? string
---@field flash? boolean

---@class DispatchAlert
---@field jobs string[]
---@field coords vector3
---@field title string
---@field message? string
---@field code? string e.g. "10-90"
---@field blip? DispatchBlip
---@field duration? number Minutes the alert and blip stay up; defaults to 5.
---@field priority? boolean Flash the alert where the dispatch supports it.

---@class DispatchBridge Server.
---@field sendAlert fun(alert: DispatchAlert)

---@class VehicleKeysBridge Server.
---@field give fun(src: number, vehicle: integer, plate?: string)
---@field remove fun(src: number, vehicle: integer, plate?: string)

---@class FuelBridge
---@field get fun(vehicle: integer): number Client only.
---@field set fun(vehicle: integer, amount: number) 0-100. On the server the vehicle's owner applies it.

---@class MedicalBridge
---@field isDead fun(src: number): boolean Dead or in last stand. On the client, any player's server id.
---@field revive fun(src: number) Server only.

---@class PhoneMessage
---@field from string Sender name or number.
---@field message string

---@class PhoneNotification
---@field title string
---@field message string

---@class PhoneBridge Server.
---@field sendMessage fun(src: number, message: PhoneMessage): boolean
---@field sendNotification fun(src: number, notification: PhoneNotification)

---@class AppearanceBridge Client.
---@field get fun(ped: integer): table? Provider-specific appearance data.
---@field set fun(ped: integer, appearance: table)

---@class NotifyOptions
---@field message string
---@field title? string
---@field type? NotifyType Defaults to "inform".
---@field duration? integer Milliseconds; defaults to 5000.

---@class NotifyBridge Client.
---@field notify fun(options: NotifyOptions)

---@class ServerNotifyBridge Server; shown through the player's client bridge.
---@field notify fun(src: number, options: NotifyOptions)

---@class ProgressProp
---@field model string|integer
---@field bone? integer
---@field pos? vector3
---@field rot? vector3

---@class ProgressOptions ox_lib progressBar options.
---@field label string
---@field duration integer Milliseconds.
---@field description? string lation_ui only.
---@field style? "bar"|"circle" ox_lib and wasabi_uikit; defaults to pebble_bridge:progressStyle.
---@field useWhileDead? boolean
---@field allowRagdoll? boolean
---@field allowCuffed? boolean
---@field canCancel? boolean
---@field disable? { move?: boolean, car?: boolean, combat?: boolean, mouse?: boolean, sprint?: boolean }
---@field anim? { dict?: string, clip?: string, flag?: integer, scenario?: string }
---@field prop? ProgressProp|ProgressProp[]

---@class ProgressBridge Client.
---@field start fun(options: ProgressOptions): boolean True when it finished, false when cancelled or busy. Blocks.
---@field isActive fun(): boolean

---@alias TextUIPosition "left"|"right"|"top"|"bottom"

---@class TextUIOptions
---@field position? TextUIPosition Defaults to "right"; providers that can't place it ignore it.
---@field icon? string Font Awesome icon name, where supported.

---@class TextUIBridge Client.
---@field show fun(text: string, options?: TextUIOptions)
---@field hide fun()
---@field isOpen fun(): boolean, string?

---@class MenuOption
---@field title string
---@field description? string
---@field icon? string Font Awesome icon name without prefix.
---@field disabled? boolean
---@field arrow? boolean
---@field args? any Passed to onSelect.
---@field onSelect? fun(args: any)

---@class MenuData ox_lib context menu data.
---@field id string
---@field title string
---@field options MenuOption[]
---@field onExit? fun()

---@class MenuBridge Client.
---@field open fun(menu: MenuData)
---@field close fun()

---@class InputRow ox_lib inputDialog row.
---@field type "input"|"number"|"checkbox"|"select"|"textarea"|string
---@field label string
---@field description? string
---@field placeholder? string
---@field default? any
---@field checked? boolean Checkbox rows.
---@field required? boolean
---@field min? number
---@field max? number
---@field options? { value: any, label: string }[] Select rows.

---@class ConfirmData
---@field header string
---@field content string

---@class InputBridge Client.
---@field dialog fun(heading: string, rows: InputRow[]): any[]? One value per row, nil when cancelled. Blocks.
---@field confirm fun(data: ConfirmData): boolean Blocks.

---@class LogEntry
---@field event string Short name, e.g. "item_given".
---@field message string
---@field src? number Player the entry is about.
---@field level? "info"|"warn"|"error"
---@field fields? table<string, any>
---@field webhook? string Discord only; overrides pebble_bridge:logWebhook.

---@class LogBridge Server.
---@field send fun(entry: LogEntry)

---@class PebbleBridgeSettings
---@field framework string
---@field inventory string
---@field target string
---@field dispatch string
---@field vehicleKeys string
---@field fuel string
---@field medical string
---@field phone string
---@field appearance string
---@field notify string
---@field progress string
---@field textUI string
---@field menu string
---@field input string
---@field log string
---@field progressStyle "bar"|"circle"
---@field logWebhook string Server only.
---@field lootWindow boolean
---@field debug boolean
---@field lootWindowSearchSeconds table<string, number>
---@field messages table<string, string>

---@class PebbleBridge
---@field name string Resource name of pebble_bridge.
---@field version string
---@field resource string Resource that loaded the bridge.
---@field context "server"|"client"
---@field settings PebbleBridgeSettings
---@field frameworkName string
---@field inventoryName string?
---@field targetName string
---@field dispatchName string
---@field vehicleKeysName string
---@field fuelName string
---@field medicalName string
---@field phoneName string
---@field appearanceName string
---@field notifyName string
---@field progressName string
---@field textUIName string
---@field menuName string
---@field inputName string
---@field logName string
---@field Framework FrameworkBridge|ClientFrameworkBridge
---@field Inventory InventoryBridge Server.
---@field Target TargetBridge Client.
---@field Dispatch DispatchBridge Server.
---@field VehicleKeys VehicleKeysBridge Server.
---@field Fuel FuelBridge
---@field Medical MedicalBridge
---@field Phone PhoneBridge Server.
---@field Appearance AppearanceBridge Client.
---@field Notify NotifyBridge|ServerNotifyBridge
---@field Progress ProgressBridge Client.
---@field TextUI TextUIBridge Client.
---@field Menu MenuBridge Client.
---@field Input InputBridge Client.
---@field Log LogBridge Server.
PebbleBridge = {}
