---@diagnostic disable: undefined-global, lowercase-global

script_name("Arizona&Rodina Helper")
script_description('Универсальный хелпер для игроков Arizona Online и Rodina Online')
script_author("MTG MODS")
script_version("2.0.0 Free")
----------------------------------------------- INIT -----------------------------------------------
local worked_dir = getWorkingDirectory():gsub('\\','/')
local IS_MOBILE = MONET_VERSION ~= nil
local IS_LAUNCHER_EDITION = false
print('Инициализация скрипта версии ' .. thisScript().version)
print('Директория: ' .. worked_dir .. '/')
----------------------------------------- INIT CRASH INFO ------------------------------------------
local errors_handler_path = worked_dir .. '/.Arizona Helper Handler.lua'
if not doesFileExist(errors_handler_path) then
	local helper_prefix = '/.Arizona Helper '
	local content = [[
-- DONT SEND ME THIS FILE, THIS IS NOT AN ERROR, BUT A SCRIPT TO DISPLAY THE ERROR IN DIALOG
-- НЕ ОТПРАВЛЯЙТЕ МНЕ ЭТОТ ФАЙЛ, ЭТО НЕ ОШИБКА, ЭТО СКРИПТ ДЛЯ ВЫВОДА ОШИБКИ ВАМ В ДИАЛОГЕ
function onSystemMessage(msg, type, script)
	if script and script.name == 'Arizona&Rodina Helper' and msg and ((msg:find('stack traceback')) or (type == 3 and not msg:find('Script died due to an error'))) then
		local errorMessage = ('{ffffff}Произошла непредусмотренная ошибка в работе скрипта, из-за чего он был отключён!\n\n' ..
		'Отправьте скриншот этого диалога в {ff9900}техподдержку MTG MODS (Telegram/Discord/BlastHack){ffffff}.\n\n' ..
		'Детали возникшей ошибки:\n{ff6666}' .. msg .. '{ffffff}\n\n' ..
		'Полный лог работы скрипта: \n{66BB6A}' .. getLog())
		sampShowDialog(123123, '{009EFF}Arizona&Rodina Helper [' .. script.version .. ']', errorMessage, 'Закрыть диалог', '', 0)
	end
end
function getLog()
	local worked_dir = getWorkingDirectory():gsub('\\','/')
	local IS_MOBILE = MONET_VERSION ~= nil
	local loader_log_path = IS_MOBILE and (worked_dir:find('neomloader', 1, true) and '/logs/neomloader.log' or '/logs/monetloader.log') or '/moonloader.log' 
	local log_path = worked_dir .. loader_log_path
    if not doesFileExist(log_path) then return 'Файл логов не найден:\n- ' .. log_path end
    local file = io.open(log_path, 'r') if not file then return 'Не удалось открыть файл логов:\n- ' .. log_path end
    local lines = {}
    local start_index = 1
    for line in file:lines() do table.insert(lines, line) end
    file:close()
    for i = #lines, 1, -1 do
        if lines[i]:find('Инициализация скрипта', 1, true) then
            start_index = i
            break
        end
    end
    local result = {}
    for i = start_index, #lines do
        local line = lines[i]
        if line:find('Arizona&Rodina Helper', 1, true) then
			if not (line:find('Script died') or line:find('.lua%:') or line:find('Loaded successfully')) then
				local clean = line:match('Arizona&Rodina Helper%: (.+)')
				if clean then table.insert(result, clean) end
			end
        end
    end
    if #result == 0 then return 'Строки с Arizona&Rodina Helper не найдены.' end
    return table.concat(result, '\n')
end
    ]]
	local file, errstr = io.open(errors_handler_path, 'w')
	if file then
		file:write(content)
		file:close()
		os.remove(worked_dir .. helper_prefix .. 'Crash Info.lua')
		os.remove(worked_dir .. helper_prefix .. 'Error Handler.lua')
		os.remove(worked_dir .. helper_prefix .. 'Errors Handler.lua')
		os.remove(worked_dir .. helper_prefix .. 'Crash Informer.lua')
	else
		print('Не удалось создать файл для обработки ошибок, ошибка: ', errstr)
	end
end
------------------------------------------- CONNECT LIBS -------------------------------------------
print('Подключение библиотек...')
require('lib.moonloader')
require('encoding').default = 'CP1251'
local u8 = require('encoding').UTF8
local ffi = require('ffi')
local effil = require('effil')
local imgui = require('mimgui')
local fa = require('fAwesome6_solid')
local sampev = require('samp.events')
local vkeys_ok, vkeys = pcall(require, 'vkeys')
local dkjson_ok, dkjson = pcall(require, "dkjson")
local memory_ok, memory = pcall(require, "memory")
local sam_ok, sam = pcall(require, "SAMemory")
local monet_ok, moon_monet = pcall(require, 'MoonMonet')
local hotkey_ok, hotkey = pcall(require, 'mimgui_hotkeys')
local pie_ok, pie = pcall(require, IS_MOBILE and 'imgui_piemenu' or 'mimgui_piemenu_mod')
local sizeX, sizeY = getScreenResolution()
print('Подключение библиотек завершено!')
------------------------------------------ JSON SETTINGS -------------------------------------------
local config_dir = worked_dir .. '/Arizona Helper'
local settings = {}
local default_settings = {
	general = {
		version = thisScript().version,
		analytics = true,
		fraction_type = '',
		mention = true,
		rp_chat = true,
		rp_weapon = true,
		accent_enable = true,
		fov = 0,
		time_weather = true,
		auto_door = false,
		camhack = true,
		piemenu = true,
		crosshair = true,
		scoreboard = true,
		auto_uninvite = false,
		mobile_fastmenu_button = true,
		mobile_stop_button = true,
		dev_chat_notified = false,
		vip_chat_notified = false,
	},
	binds = {
		mainmenu = '[113]',
		fastmenu = '[69]',
		leader_fastmenu = '[71]',
		action = '[13]',
		command_stop = '[123]'
	},
	vip = {
	},
	ui = {
		auto_dpi = false,
		dpi = 1.0,
        theme = 0,
		transparent = 75,
		moonmonet_color = 40703,
		message_color = 40703
	},
    mj = {
		auto_time = true,
		auto_bodycam = true,
		anti_screpki = true,
		auto_doklad_damage = true,
    },
	md = {
		auto_doklad_damage = true,
	},
	mh = {
		price = {
			ant = 50000,
			recept = 100000,
			heal = 200000,
			heal_vc = 2000,
			healactor = 800000,
			healactor_vc = 2000,
			healbad = 400000,
			medosm = 800000,
			mticket = 400000,
			med7 =  1000000,
			med14 = 2000000,
			med30 = 3500000,
			med60 = 5000000,
		},
		heal_in_chat = {
			enable = true,
			auto_heal = false
		},
	},
	smi = {
		ads_buttons = true,
		ads_history = true,
		notify_new_ads = true,
	},
	lc = {
		price = {
			avto1 = 200000,
			avto2 = 360000,
			avto3 = 410000,
			moto1 = 300000,
			moto2 = 350000,
			moto3 = 450000,
			fish1 = 500000,
			fish2 = 550000,
			fish3 = 590000,
			swim1 = 500000,
			swim2 = 550000,
			swim3 = 590000,
			gun1 = 1000000,
			gun2 = 1090000,
			gun3 = 1150000,
			hunt1 = 1000000,
			hunt2 = 1100000,
			hunt3 = 1190000,
			klad1 = 1100000,
			klad2 = 1200000,
			klad3 = 1250000,
			taxi1 = 800000,
			taxi2 = 1150000,
			taxi3 = 1250000,
			mexa1 = 800000,
			mexa2 = 1150000,
			mexa3 = 1250000,
			fly1 = 1200000,
			fly2 = 1200000,
			fly3 = 1200000,
			train1 = 500000 -- rodina
		},
		auto_find_clorest_znak = true,
	},
	fd = {
		doklads = {
			togo = true,
			here = true,
			finished = true,
		},
	}, 
	mafia = {
		finkovozka = {
			enable = true,
			max = 50000000,
		},
	},
	gov = {
		anti_trivoga = true,
		custom_zeks = true,
	},
	ins = {
		anti_trivoga = true,
		hint_in_sort = true,
		notify_new_ticket = true,
	},
	windows_pos = {
		pie = {x = sizeX * 0.7, y = sizeY * 0.7},
		patrool_menu = {x = sizeX / 2, y = sizeY / 2},
		post_menu = {x = sizeX / 2, y = sizeY / 2},
		wanteds_menu = {x = sizeX / 1.2, y = sizeY / 2},
		zeks_menu = {x = sizeX / 1.2, y = sizeY / 2},
		mobile_fastmenu_button = {x = sizeX / 8.5, y = sizeY / 2.3},
	},
}
function safe_encode_json(value)
	if dkjson_ok then
		local ok, encoded = pcall(dkjson.encode, value, {indent = true})
		if ok and type(encoded) == 'string' then return encoded end
	end
	local ok, encoded = pcall(encodeJson, value)
	if ok and type(encoded) == 'string' then return encoded end
	return nil, ok and 'JSON encoder returned a non-string value' or tostring(encoded)
end
local atomic_file_counter = 0
function copy_default_value(value)
	if type(value) ~= 'table' then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = copy_default_value(item) end
	return result
end
function is_dense_array(value)
	if type(value) ~= 'table' then return false end
	local count, maximum = 0, 0
	for key in pairs(value) do
		if type(key) ~= 'number' or key < 1 or key % 1 ~= 0 then return false end
		count = count + 1
		if key > maximum then maximum = key end
	end
	return count > 0 and count == maximum
end
function clear_table(value)
	for key in pairs(value) do value[key] = nil end
end
function merge_defaults(default, loaded)
	local has_changes = false
	if is_dense_array(default) then
		if next(loaded) ~= nil and not is_dense_array(loaded) then
			clear_table(loaded)
			for index, value in ipairs(default) do loaded[index] = copy_default_value(value) end
			return true
		end
		-- User-owned lists are replaced as a whole, never merged by numeric index.
		return false
	end
	if is_dense_array(loaded) and next(default) ~= nil then
		clear_table(loaded)
		for key, value in pairs(default) do loaded[key] = copy_default_value(value) end
		return true
	end
	for key, value in pairs(default) do
		if type(value) == 'table' then
			if type(loaded[key]) ~= 'table' then
				loaded[key] = copy_default_value(value)
				has_changes = true
			elseif merge_defaults(value, loaded[key]) then
				has_changes = true
			end
		elseif loaded[key] == nil then
			loaded[key] = value
			has_changes = true
		end
	end
	return has_changes
end
function remove_file_if_present(path)
	if not doesFileExist(path) then return true end
	local removed, err = os.remove(path)
	if not removed then return false, tostring(err or 'remove failed') end
	return true
end
function preserve_invalid_file(path)
	if not doesFileExist(path) then return true end
	atomic_file_counter = atomic_file_counter + 1
	local backup_path = path .. '.invalid.' .. tostring(os.time()) .. '.' .. tostring(atomic_file_counter)
	local moved, err = os.rename(path, backup_path)
	if not moved then return false, tostring(err or 'не удалось сохранить поврежденный файл') end
	return true, backup_path
end
function atomic_write_file(path, content)
	if type(content) ~= 'string' then return false, 'content is not a string' end
	atomic_file_counter = atomic_file_counter + 1
	local suffix = tostring(os.time()) .. '.' .. tostring(atomic_file_counter)
	local temporary_path = path .. '.tmp.' .. suffix
	local file, open_error = io.open(temporary_path, 'wb')
	if not file then return false, tostring(open_error or 'cannot open temporary file') end
	local write_ok, write_result, write_error = pcall(file.write, file, content)
	local flush_ok, flush_result, flush_error = pcall(file.flush, file)
	local close_ok, close_result, close_error = pcall(file.close, file)
	local problem
	if not write_ok then problem = tostring(write_result)
	elseif not write_result then problem = tostring(write_error or 'write failed')
	elseif not flush_ok then problem = tostring(flush_result)
	elseif not flush_result then problem = tostring(flush_error or 'flush failed')
	elseif not close_ok then problem = tostring(close_result)
	elseif not close_result then problem = tostring(close_error or 'close failed') end
	if problem then
		remove_file_if_present(temporary_path)
		return false, problem
	end
	local moved, move_error = os.rename(temporary_path, path)
	if moved then return true end
	if not doesFileExist(path) then
		remove_file_if_present(temporary_path)
		return false, tostring(move_error or 'cannot move temporary file into place')
	end
	local backup_path = path .. '.bak.' .. suffix
	local backed_up, backup_error = os.rename(path, backup_path)
	if not backed_up then
		remove_file_if_present(temporary_path)
		return false, 'replace failed: ' .. tostring(move_error) .. '; backup failed: ' .. tostring(backup_error)
	end
	local replaced, replace_error = os.rename(temporary_path, path)
	if not replaced then
		local restored, restore_error = os.rename(backup_path, path)
		remove_file_if_present(temporary_path)
		return false, 'replace failed: ' .. tostring(replace_error) .. (restored and '' or '; restore failed: ' .. tostring(restore_error))
	end
	local backup_removed, remove_error = remove_file_if_present(backup_path)
	if not backup_removed then print('Не удалось удалить временную копию ' .. backup_path .. ': ' .. tostring(remove_error)) end
	return true
end
function write_json_file(path, value)
	local content, encode_error = safe_encode_json(value)
	if not content then return false, 'JSON encode failed: ' .. tostring(encode_error or 'unknown error') end
	return atomic_write_file(path, content)
end
function save_settings()
	local saved, err = write_json_file(config_dir .. '/Settings.json', settings)
	if not saved then
		print('Не удалось сохранить настройки: ' .. tostring(err))
		return false
	end
	print('Настройки успешно сохранены!')
	return true
end
function load_default_settings()
	settings = copy_default_value(default_settings)
	if save_settings() then print('Настройки по умолчанию восстановлены!') end
end
function load_settings()
	if not doesDirectoryExist(config_dir) then createDirectory(config_dir) end
	local settings_path = config_dir .. '/Settings.json'
	if not doesFileExist(settings_path) then
		load_default_settings()
		return
	end
	local file, open_error = io.open(settings_path, 'r')
	if not file then
		print('Не удалось открыть настройки: ' .. tostring(open_error or 'unknown error'))
		settings = copy_default_value(default_settings)
		return
	end
	local read_ok, contents = pcall(file.read, file, '*a')
	file:close()
	if not read_ok or type(contents) ~= 'string' or contents == '' then
		print('Файл настроек пуст или не читается; восстановлены настройки по умолчанию')
		local preserved, preserve_error = preserve_invalid_file(settings_path)
		if not preserved then
			print('Could not preserve invalid settings file: ' .. tostring(preserve_error))
			settings = copy_default_value(default_settings)
			return
		end
		load_default_settings()
		return
	end
	local decode_ok, loaded = pcall(decodeJson, contents)
	if not decode_ok or type(loaded) ~= 'table' then
		print('JSON настроек поврежден; восстановлены настройки по умолчанию')
		local preserved, preserve_error = preserve_invalid_file(settings_path)
		if not preserved then
			print('Could not preserve invalid settings file: ' .. tostring(preserve_error))
			settings = copy_default_value(default_settings)
			return
		end
		load_default_settings()
		return
	end
	settings = loaded
	local changed = merge_defaults(default_settings, settings)
	if settings.general.version ~= thisScript().version then
		settings.general.version = thisScript().version
		changed = true
	end
	if changed then
		print('Обновление настроек до текущей версии...')
		if not save_settings() then print('Не удалось сохранить обновленные настройки') end
	end
	print('Настройки успешно загружены!')
end
function isMode(mode) return settings.general.fraction_type == mode end
local auto_accept_docs_excluded_modes = {mafia = true, ghetto = true}
load_settings()
--------------------------------------------- AUTO DPI ---------------------------------------------
if not settings.ui.auto_dpi then
	print('Автоматическое определение DPI интерфейса...')
	if IS_MOBILE then
		settings.ui.dpi = MONET_DPI_SCALE
	else
		local width_scale = sizeX / 1366
		local height_scale = sizeY / 768
		settings.ui.dpi = (width_scale + height_scale) / 2
	end
	settings.ui.auto_dpi = true
	settings.ui.dpi = tonumber(string.format('%.3f', settings.ui.dpi))
	print('DPI интерфейса: ' .. settings.ui.dpi)
	save_settings()
end
------------------------------------------ JSON & MODULES ------------------------------------------
local modules = {
	player = {
		name = 'Игрок',
		path = config_dir .. "/Player.json",
		data = {
			nick = '',
			name_surname = '',
			sex = 'Мужчина',
			fraction = 'none',
			fraction_tag = '',
			fraction_rank = '',
			fraction_rank_number = 0,
			accent = '[Иностранный акцент]:'
		}
	},
	departament = {
		name = 'Рация Департамента',
		path = config_dir .. "/Departament.json",
		data = {
			anti_skobki = false,
			dep_fm = '-',
			dep_tag1 = '',
			dep_tag2 = '[Всем]',
			dep_tags = {
				"[Всем]",
				"[Похитители]",
				"[Террористы]",
				"[Диспетчер]",
				'skip',
				"[МЮ]",
				"[Мин.Юст.]",
				"[ЛСПД]",
				"[СФПД]",
				"[ЛВПД]",
				"[РКШД]",
				"[СВАТ]",
				"[ФБР]",
				'skip',
				"[МО]",
				"[Мин.Обороны]",
				"[ЛСа]",
				"[СФа]",
				"[ТСР]",
				'skip',
				"[МЗ]",
				"[МЗП]",
				"[Мин.Здрав.]",
				"[ЛСМЦ]",
				"[СФМЦ]",
				"[ЛВМЦ]",
				"[ДМЦ]",
				"[ПД]",
				'skip',
				"[ЦА]",
				"[ЦЛ]",
				"[СК]",
				"[Пра-во]",
				"[Губернатор]",
				"[Прокурор]",
				"[Судья]",
				'skip',
				"[СМИ]",
				"[СМИ ЛС]",
				"[СМИ СФ]",
				"[СМИ ЛВ]",
			},
			dep_tags_en = {
				"[ALL]",
				'skip',
				"[MJ]",
				"[Min.Just.]",
				"[LSPD]",
				"[SFPD]",
				"[LVPD]",
				"[RCSD]",
				"[SWAT]",
				"[FBI]",
				'skip',
				"[MD]",
				"[Min.Def.]",
				"[LSa]",
				"[SFa]",
				"[MSP]",
				'skip',
				"[MH]",
				"[MHF]",
				"[Min.Health]",
				"[LSMC]",
				"[SFMC]",
				"[LVMC]",
				"[JMC]",
				"[FD]",
				'skip',
				"[GOV]",
				'[Governor]',
				"[Prosecutor]",
				"[Judge]",
				"[LC]",
				"[INS]",
				'skip',
				"[CNN]",
				"[CNN LS]",
				"[CNN LV]",
				"[CNN SF]",
			},
			dep_tags_custom = {},
			dep_fms = {
				'-',
				'- з.к. -',
			}
		}
	},
	commands = {
		name = 'Команды',
		path = config_dir .. "/Commands.json",
		data = {
			personal = {
				{cmd = 'time', description = 'Посмотреть время',  text = '/me взглянул{sex} на свои часы с гравировкой Arizona Helper by MTG MODS&/time&/do На часах видно время {get_time} и дату {get_date}.', arg = '', enable = true, waiting = '2', bind = "{}"},
			},
			fraction = {
				my = {},
				police_or_prison = {
					{cmd = 'cuff', description = 'Надеть наручники',  text = '/do Наручники на поясе.&/cuff {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'uncuff', description = 'Снять наручники',  text = '/do Ключи от наручников на поясе.&/me достаёт ключ от наручников с пояса&/uncuff {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'gtm', description = 'Повести за собой',  text = '/todo Следуйте за мной*указывая направление&/gotome {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'ungtm', description = 'Перестать вести за собой',  text = '/todo Оставайтесь здесь*указывая на место рядом&/ungotome {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 't', description = 'Достать тазер',  text = '/taser', arg = '', enable = true, waiting = '2', bind = "[18,49]" },
					{cmd = 'fr', description = 'Полный обыск',  text = '/todo Стойте спокойно*надевая резиновые перчатки&/frisk {id}&/me прощупывает все карманы задержанного', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'take', description = 'Изъять предметы у игрока (6+)', text = '/me готовит зип-пакет для изъятия предметов&/take {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true },
				},
				police = {
					{cmd = '55', description = 'Проведение 10-55', text = '/r {my_doklad_nick} на CONTROL. Провожу 10-55 в районе {get_area} ({get_square}), CODE 4.&/m Водитель {get_drived_car} внимание!&/m Говорит {fraction}! Снизьте скорость и прижмитесь к обочине.&/m После остановки заглушите двигатель, и не выходите из транспорта.&/m В случае неподчинения вы будете объявлены в розыск!', arg = '', enable = true, waiting = '2', bind = "[101]"},
					{cmd = '66', description = 'Проведение 10-66', text = '/r {my_doklad_nick} на CONTROL. Провожу 10-66 в районе {get_area} ({get_square}), CODE 3!&/m Водитель {get_drived_car} внимание!&/m Говорит {fraction}! Немедленно прижмитесь к обочине!&/m В случае неподчинения по вам будет открыт огонь!', arg = '', enable = true, waiting = '2', bind = "[102]"},
					{cmd = 'zd', description = 'Приветствие игрока', text = 'Здравствуйте, я {my_ru_nick} - {fraction_rank} {fraction_tag}&Чем я могу Вам помочь?', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'bk', description = 'Запрос помощи с координатами', text = '/me достал{sex} свой КПК и отправил{sex} координаты в базу данных {fraction_tag}&/bk 10-20&/r {my_doklad_nick} на CONTROL. Срочно нужна помощь, отправил{sex} свои координаты!', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'fara', description = 'Оставить отпечаток на фаре', text = '/me коснулся левой фары {get_nearest_car}&/do Отпечаток успешно оставлен на левой фаре транспортного средства.', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'pas', description = 'Запрос документов',  text = 'Здравствуйте, управление {fraction_tag}, я {fraction_rank} {my_ru_nick}&/do Слева на груди жетон полицейского, справа именная нашивка с именем.&/me достаёт своё удостоверение из кармана&/showbadge {id}&Прошу предъявить документ, удостоверяющий вашу личность.&/n @{get_nick({id})}, введите /showpass {my_id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'ts', description = 'Выписать штраф',  text = '/do Планшет находится в кармане формы.&/writeticket {id} {arg}&/me вносит изменения в базу штрафов&/todo Оплатите штраф*убирая планшет обратно в карман', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'find', description = 'Поиск игрока',  text = '/me достал{sex} свой КПК и зайдя в базу данных {fraction_tag} открыл{sex} дело гражданина N{id}&/me нажал{sex} на кнопку GPS-отслеживания местоположения гражданина&/find {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'vnsearch', description = 'Проверить номер ближайшего т/с', text = '/me достаёт служебный КПК и открывает базу регистрации транспорта&/do На экране КПК открыта форма поиска по номерному знаку.&/me вводит номерной знак автомобиля и отправляет запрос в базу данных&/vnsearch {get_near_car_id}', arg = '', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'prs', description = 'Погоня за преступником',  text = '/me достал{sex} свой КПК и зайдя в базу данных {fraction_tag} открыл{sex} дело преступника N{id}&/me нажал{sex} на кнопку GPS-отслеживания местоположения гражданина&/pursuit {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'su', description = 'Выдать розыск',  text = '/me достал{sex} свой КПК и открыл{sex} базу данных преступников&/me вносит изменения в базу данных преступников&/su {id} {number} {arg}&/z {id}&/todo Отлично, преступник в розыске*убирая КПК', arg = '{id} {number} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'fsu', description = 'Запросить выдачу розыска',  text = '/do Рация на тактическом поясе.&/me достал{sex} рацию с пояса, и связавшись с диспетчером, запросил{sex} объявление человека в розыск&/r {my_doklad_nick} на CONTROL.&/r Прошу обьявить в розыск {number} степени дело N{id}. Причина: {arg}', arg = '{id} {number} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'givefsu', description = 'Выдача розыска по запросу',  text = '/r 10-4, объявляю гражданина в розыск по запросу офицера {get_rp_nick({id})}!&/me достал{sex} свой КПК и открыл{sex} базу данных преступников&/me вносит изменения в базу данных преступников&/su {get_form_su} (по запросу офицера {get_rp_nick({id})})&/todo Отлично, розыск по запросу офицера {get_rp_nick({id})} выдан*убирая КПК', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'unsu', description = 'Понизить розыск',  text = '/me достал{sex} свой КПК и открыл{sex} базу данных преступников&/me найдя дело N{id} вносит изменения в базу данных преступников&/unsu {id} {number} {arg}', arg = '{id} {number} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'clear', description = 'Снять розыск',  text = '/me достаёт свой КПК и открывает базу данных преступников&/me найдя дело N{id} вносит изменения в базу данных преступников&/clear {id}&/do Дело N{id} больше не находится в списке разыскиваемых преступников.', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'bot', description = 'Изъять скрепки у игрока (взлом наручников)',  text = '/me увидел{sex} что задержанный использует скрепки для взлома наручников&/bot {id}&/todo Вы что себе позволяете?!*изымая скрепки у {get_rp_nick({id})}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'ss', description = 'Кричалка',  text = '/s Всем поднять руки вверх, работает {fraction_tag}!', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'frl', description = 'Первичный обыск',  text = 'Сейчас я проверю у вас наличие оружия или других острых предметов, не двигайтесь.&/me прощупывает тело задержанного человека&/me прощупывает карманы задержанного человека', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'inc', description = 'Затащить в транспорт',  text = '/todo Наклоните голову*открывая заднюю дверь транспорта&/incar {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'pl', description = 'Выбросить игрока из его транспорта',  text = '/pull {id}&/do Задержанный на земле.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'mr', description = 'Зачитать правило Миранды',  text = 'Вы имеете право хранить молчание.&Всё, что вы скажете, может и будет использовано против вас в суде.&Вы имеете право на 1 телефонный звонок, например для вызова частного адвоката.&Ваш адвокат может присутствовать при допросе.&Если вы не можете оплатить услуги адвоката, он будет предоставлен вам государством.&Вам ясны Ваши права?', arg = '', enable = true, waiting = '2', bind = "{}"},	
					{cmd = 'unmask', description = 'Снять балаклаву с игрока',  text = '/do На лице задержанного балаклава.&/unmask {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'arr', description = 'Арестовать (в участке)',  text = '/me включает свой бортовой компьютер и вводит код доступа сотрудника&/me заходит в раздел оформления протоколов задержаний и указывает данные&/do Протокол задержания заполнен.&/me вызывает по рации дежурный наряд участка и передаёт им задержанного человека&/arrest', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'bribe', description = 'Получение взятки от игрока',  text = '/do Гражданин сейчас ведёт запись через аудио-видео устройства?&/n @{get_nick({id})}, отвечайте на РП, например /do Нет.&{pause}&/do Телефон в кармане.&/me достал{sex} телефон, открыл{sex} заметки, и что-то туда написал{sex}&/do В заметках телефона написан такой текст: {arg}&/todo Что скажете?*показав телефон преступнику возле себя&{pause}&/bribe {id} {arg} 1', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'drugs', description = 'Провести экспертизу укропа',  text = '/do На тактическом поясе прикреплён подсумок.&/me открывает подсумок и достаёт из него набор для экспертизы укропа&/me берёт из набора пробирку с этиловым спиртом&/me засыпает найденное вещество в пробирку&/me достаёт из подсумка тест Имуно-Хром-10 и добавляет его в пробирку&/do В пробирке с этиловым спиртом находится неизвестное вещество и Имуно-Хром-10.&/me аккуратными движениями взбалтывает пробирку&/do От теста Имуно-Хром-10 содержимое пробирки изменило цвет.&/todo Да, это точно укроп*увидев что содержимое пробирки изменило цвет&/me убирает пробирку обратно в подсумок и закрывает его', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'rbomb', description = 'Деактивировать бомбу',  text = '/do На тактическом поясе прикреплён сапёрный набор.&/me снимает с пояса сапёрный набор и кладет его на землю, затем открывает его&/do Открытый сапёрный набор находится на земле.&/me достаёт из сапёрного набора пакет с жидким азотом и кладет его на землю&/me достаёт из сапёрного набора отвёртку&/do Отвертка в руках, а пакет с жидким азотом на земле.&/do На корпусе бомбы находится 2 болтика.&/me откручивает болтики с бомбы и убирает их вместе с отвёрткой в сторону&/me аккуратным движением руки вскрывает крышку бомбы&/me внимательно осматривает бомбу&/do Внутри бомбы видна детонирующая часть.&/me достаёт из сапёрного набора кусачки&/do Кусачки в руках.&/me аккуратным движением кусачек разрезает красный провод бомбы&/do Таймер остановился, тиканье со стороны бомбы не слышно.&/me берёт в руки охлаждающий пакет с жидким азотом и кладёт его на детонирующую часть бомбы&/removebomb&/do Бомба обезврежена.&/me убирает кусачки и отвёртку обратно в саперный набор и закрывает его', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'delo', description = 'Расследование убийства',  text = '/do Сотрудник прибыл на место убийства.&/todo Такс, что же здесь произошло*осматривая место убийства&/me осматривает и  изучает все улики&{pause}&/me достаёт из подсумка бланк для расследования и ручку&/me заполняет бланк расследования записывая все изученные улики&{pause}&/me записывает в бланк точную дату и время убийства&{pause}&/do Найдено орудие убийства.&/me записывает в бланк орудие убийства&{pause}&/do Бланк расследования убийства полностью заполнен.&/todo Отлично, расследование окончено*убирая бланк в карман', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'giveplate', description = 'Выдача разрешений на номера',  text = '/do Бланк и ручка в нагрудном кармане.&/me достаёт ручку и бланк из нагрудного кармана&/me заполняет бланк для выдачи разрешения на номерной знак&/do Бланк полностью заполнен.&/todo Вот ваше разрешение, берите*убирая ручку в нагрудный карман&/giveplate {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'agenda', description = 'Выдача повестки игроку',  text = '/do В папке с документами лежит ручка и пустой бланк с надписью Повестка.&/me достаёт из папки ручку с пустым бланком повестки&/me начинает заполнять все необходимые поля на бланке повестки&/do Все данные в повестке заполнены.&/me ставит на повестку штамп и печать {fraction_tag}&/do Готовый бланк повестки в руках.&/todo Не забудьте явиться в военкомат по указанному адресу в указанное время*передавая повестку&/agenda {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'mj_grp1', description = 'Разбор завалов', text = '/me наклонившись к завалу, крепко схватил{sex} его и поднял{sex} его из земли', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'mj_grp2', description = 'Перенос завалов', text = '/me наклоняется к общей куче завалов и бросает туда завал со своих рук', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_patrool_start', description = 'Доклад: Начало патруля', text = '/r {my_doklad_nick} на CONTROL.&/r Начинаю патруль, нахожусь в районе {get_area} ({get_square}).&/r Занимаю маркировку {get_patrool_mark}{get_car_units_report}, состояние {get_patrool_code}.&/vdesc {get_patrool_mark}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_patrool_doklad', description = 'Доклад: патрулирование', text = '/r {my_doklad_nick} на CONTROL.&/r Продолжаю патруль, нахожусь в районе {get_area} ({get_square}).&/r Патрулирую уже {get_patrool_format_time}{get_car_units_report}, состояние {get_patrool_code}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_patrool_stop', description = 'Доклад: Конец патруля', text = '/r {my_doklad_nick} на CONTROL.&/r Завершаю патруль, освобождаю маркировку {get_patrool_mark}, состояние {get_patrool_code}&/r Патрулировал{sex} {get_patrool_format_time}&/delvdesc&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_arrest', description = 'Доклад: Арест преступника', text = '/r {my_doklad_nick} на CONTROL. Преступник {arg} посажен в КПЗ!&{screenshot}', arg = '{arg}', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_code0', description = 'Доклад: Нападение (CODE 0)', text = '/r {my_doklad_nick} на CONTROL. На меня напали в районе {get_area} ({get_square}), состояние CODE 0!&/rb Нападающий: {get_nick({id})}[id], он(-а) использует {arg}&{screenshot}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post_start', description = 'Доклад: Заступить на пост', text = '/r Докладывает {my_doklad_nick}. Заступаю на пост {get_post_name}, состояние {get_post_code}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post', description = 'Доклад: Состоянии поста', text = '/r Докладывает {my_doklad_nick}. Пост: {get_post_name}, состояние {get_post_code}&/r Нахожусь на посту уже {get_post_format_time}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post_stop', description = 'Доклад: Покинуть пост', text = '/r {my_doklad_nick} на CONTROL. Пост: {get_post_name}, состояние {get_post_code}.&/r Освобождаю пост! Простоял{sex} на посту: {get_post_format_time}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
				},
				fbi = {
					{cmd = 'doc', description = 'Запросить документы (FBI)',  text = 'Здравствуйте, я {fraction_rank} {fraction_tag}&/do Слева на груди спецжетон ФБР.&/me указывает пальцем на свой спецжетон на груди&Прошу предъявить документ, удостоверяющий вашу личность.&/n @{get_nick({id})}, введите /showpass {my_id} или /showbadge {my_id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'priton1', description = 'Обнаружен притон',  text = '/d ФБР - МЮ: В опасном районе найден притон с укропом!&/d ФБР - МЮ: Желающие присоединиться к рейду - в гараж ЛСПД&/d ФБР - МЮ: Возьмите с собой оружие, бронежилет, и обязательно маску!', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'priton2', description = 'Прибытие на притон',  text = '/d ФБР - МЮ: Мы прибыли на территорию притона с укропом! Я куратор спецоперации.&/d ФБР - МЮ: Оцепляйте территорию, и никого не впускайте на территорию притона с укропом.&/d ФБР - МЮ: Кусты укропа срезают только агенты, остальные защищают!', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'priton3', description = 'Конец притона',  text = '/d ФБР - МЮ: Спецоперация "Притон" окончена!&/d ФБР - МЮ: Всем спасибо за участие, можете быть свободны!&/d ФБР - МЮ: Не забудьте убрать ограждения с территории.', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'gwarn', description = 'Выдать спецвыговор',  text = '/do КПК находится на поясном держателе.&/me берёт в руки свой КПК и включает его&/me открыв базу данных {fraction_tag} переходит в раздел управление сотрудниками других организаций&/me открывает дело нужного сотрудника и вносит в него изменения&/do Изменения успешно сохранены.&/gwarn {id} {arg}&/me выходит из базы данных {fraction_tag} и выключив КПК убирает его на поясной держатель', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'ungwarn', description = 'Снять спецвыговор',  text = '/do КПК находится на поясном держателе.&/me берёт в руки свой КПК и включает его&/me открыв базу данных {fraction_tag} переходит в раздел управление сотрудниками других организаций&/me открывает дело нужного сотрудника и вносит в него изменения&/do Изменения успешно сохранены.&/ungwarn {id}&/me выходит из базы данных {fraction_tag} и выключив КПК убирает его на поясной держатель', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'dismiss', description = 'Уволить госслужащего (1-4)',  text = '/do КПК находится на поясном держателе.&/me берёт в руки свой КПК и включает его&/me открыв базу данных {fraction_tag} переходит в раздел управление сотрудниками других организаций&/me открывает дело нужного сотрудника и вносит в него изменения&/do Изменения успешно сохранены.&/dismiss {id} {arg}&/me выходит из базы данных {fraction_tag} и выключив КПК убирает его на поясной держатель', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
				},
				army = {
					{cmd = 'pas', description = 'Проверка документов (кпп)', text = 'Здравствуйте, я {fraction_rank} {fraction_tag} - {my_doklad_nick}.&/do Удостоверение находится в левом кармане брюк.&/me достал{sex} удостоверение и раскрыл{sex} его перед человеком.&/do В удостоверении указано: {fraction} - {fraction_rank} {my_doklad_nick}.&Назовите причину прибытия на территорию нашей базы.&И предоставьте мне свои документы для проверки!', arg = '', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'agenda', description = 'Выдача повестки игроку',  text = '/do В папке с документами лежит ручка и пустой бланк с надписью Повестка.&/me достаёт из папки ручку с пустым бланком повестки&/me начинает заполнять все необходимые поля на бланке повестки&/do Все данные в повестке заполнены.&/me ставит на повестку штамп и печать {fraction_tag}&/do Готовый бланк повестки в руках.&/todo Не забудьте явиться в военкомат по указанному адресу в указанное время*передавая повестку&/agenda {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'doklad_post_start', description = 'Доклад: Заступить на пост', text = '/r Докладывает {my_doklad_nick}. Заступаю на пост {get_post_name}, состояние {get_post_code}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post', description = 'Доклад: Состоянии поста', text = '/r Докладывает {my_doklad_nick}. Пост: {get_post_name}, состояние {get_post_code}&/r Нахожусь на посту уже {get_post_format_time}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post_stop', description = 'Доклад: Покинуть пост', text = '/r {my_doklad_nick} на CONTROL. Пост: {get_post_name}, состояние {get_post_code}.&/r Освобождаю пост! Простоял{sex} на посту: {get_post_format_time}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_code0', description = 'Доклад: Нападение (CODE 0)', text = '/r {my_doklad_nick} на CONTROL. На меня напали в районе {get_area} ({get_square}), состояние CODE 0!&/rb Нападающий: {get_nick({id})}[id], он(-а) использует {arg}&{screenshot}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_armypatrool_start', description = 'Начало армейского патруля', text = '/r Докладывает {my_doklad_nick}. Начинаю патрулирование поста {get_patrool_post}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_armypatrool', description = 'Доклад армейского патруля', text = '/r Докладывает {my_doklad_nick}. Продолжаю патрулирование поста {get_patrool_post}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_armypatrool_stop', description = 'Завершение армейского патруля', text = '/r Докладывает {my_doklad_nick}. Завершаю патрулирование поста {get_patrool_post}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
				},
				prison = {
					{cmd = 'carcer', description = 'Посадка игрока в карцер',text = '/do На поясе висит связка ключей.&/me прислонив заключённого к стене, снял ключ со связки, открыл дверцу камеры&/me лёгкими движениями рук затолкнул заключённого в камеру, после чего закрыл её&/me лёгкими движениями рук закрепил ключ к связке&/carcer {id} {number} {arg}',arg = '{id} {number} {arg}', enable = true, waiting = '2'},
					{cmd = 'setcarcer', description = 'Смена карцера игроку', text = '/do На поясе висит связка ключей.&/me лёгкими движениями рук снял ключ со связки, открыл свободную камеру и камеру заключённого&/me вытолкнул заключённого из первой камеры, затолкнул во вторую, закрыв двери обоих камер&/me лёгкими движениями рук закрепил ключ к связке&/setcarcer {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2'},
					{cmd = 'uncarcer', description = 'Выпуск игрока из карцера', text = '/do На поясе висит связка ключей.&/me движениями рук снял ключ со связки, открыл камеру и вытолкнул из неё заключённого&/me закрыл дверцу камеры, закрепил ключ к связке&/uncarcer {id}', arg = '{id}', enable = true, waiting = '2' },
					{cmd = 'punishsu', description = 'Повысить уровень наказания.', text ='/me достаёт свой КПК и открывает базу данных тюрьмы&/me вносит изменения в базу данных тюрьмы&/do Изменения занесены в базу данных тюрьмы.&/punish {id} {number} 2 {arg}', arg = '{id} {number} {arg}', enable = true, waiting = '2'},
					{cmd = 'punishclear', description = 'Понизить уровень наказания', text = '/me достаёт блокнот из нагрудного кармана&/do Блокнот в руке.&/me открывает его на странице с записями о поведении заключенных.&/do В блокноте видна запись: "{get_rp_nick({id})}, примерное поведение...&/do ...участие в уборке территории, отсутствие нарушений."&/me берёт ручку и записывает новую информацию о заключённом.&/do В блокноте добавлена запись: "Рекомендация на сокращение срока...&/do ...на {number} года за добросовестное выполнение обязанностей."&/me закрывает блокнот и убирает его обратно в карман формы.&/do Данные о заключённом зафиксированы...&/do ...для последующего рассмотрения администрацией.&/punish {id} {number} 1 {arg}', arg = '{id} {number} {arg}', enable = true, waiting = '2'},
				},
				hospital = {
					{cmd = 'zd', description = 'Приветствие игрока', text = 'Здравствуйте, я {my_ru_nick} - {fraction_rank} {fraction_tag}&Чем я могу Вам помочь?', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'go', description = 'Позвать игрока за собой', text = 'Хорошо {get_ru_nick({id})}, следуйте за мной.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'hl', description = 'Обычное лечение игрока', text = '/me достаёт из своего медкейса нужное лекарство и передаёт его человеку напротив&/todo Принимайте это лекарство, оно вам поможет*улыбаясь&/heal {id} {get_price_heal}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'hla', description = 'Лечение охранника игрока',  text = '/me достаёт из своего медкейса лекарство и передаёт его человеку напротив&/todo Давайте своему охраннику это лекарство, оно ему поможет*улыбаясь&/healactor {id} {get_price_actorheal}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'hlb', description = 'Лечение игрока от зависимости укропа',  text = '/me достаёт из своего медкейса таблетки от зависимости укропа и передаёт их пациенту напротив&/todo Принимайте эти таблетки, и в скором времени Вы излечитесь от зависимости укропа*улыбаясь&/healbad {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'mt', description = 'Медосмотр для военного билета',  text = 'Хорошо, сейчас я проведу вам медосмотр для получения военного ... &... билета по состоянию здоровья, но шанс на успех всего 1 процент!&/mticket {id} {get_price_mticket}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'pilot', description = 'Медосмотр для пилотов',  text = 'Хорошо, сейчас я проведу вам медосмотр для пилотов.&/medcheck {id} {get_price_medosm}&{pause}&Итак...&/me достаёт из медкейса стерильные перчатки и надевает их на руки&/do Перчатки на руках.&/todo Начнём медосмотр*улыбаясь.&Сейчас я проверю ваше горло, откройте рот и высуните язык.&/me достаёт из медкейса фонарик и включив его осматривает горло человека напротив&Хорошо, можете закрывать рот, сейчас я проверю ваши глаза.&/me проверяет реакцию человека на свет, посветив фонарик в глаза&/do Зрачки глаз обследуемого человека сузились.&/todo Отлично*выключая фонарик и убирая его в медкейс&Такс, сейчас я проверю ваше сердцебиение, поэтому приподнимите верхнюю одежду!&/me достаёт из медкейса стетоскоп и приложив его к груди человека проверяет сердцебиение&/do Сердцебиение в районе 65 ударов в минуту.&/todo С сердцебиением у вас всё в порядке*убирая стетоскоп обратно в медкейс&/me снимает со своих рук использованные перчатки и выбрасывает их&Ну что ж я могу вам сказать, со здоровьем у вас всё в порядке, вы свободны!', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'medin', description = 'Оформление игроку медстраховки',  text = 'Для оформления медстраховки Вам необходимо оплатить определённую сумму.&Стоимость зависит от срока действия будущей медстраховки.&На 1 неделю - 400.000. На 2 недели - 800.000. На 3 недели - 1.200.000.&Итак, скажите, на какой срок Вам оформить медстраховку?&{pause}&/me достаёт из своего медкейса пустой бланк медстраховки, ручку и печать {fraction_tag}&/me открывает бланк медстраховки и начинает его заполнять, затем ставит печать {fraction_tag}&/me полностью заполнив бланк медстраховки убирает ручку и печать обратно в свой медкейс&/givemedinsurance {id}&/todo Вот ваша медстраховка, берите*протягивая бланк с медстраховкой человеку напротив себя', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'med', description = 'Оформление игроку медкарты',  text = 'Оформление медкарты платное и зависит от её срока действия!&Медкарта на 7 дней - {get_price_med7}&Медкарта на 14 дней - {get_price_med14}&Медкарта на 30 дней - {get_price_med30}&Медкарта на 60 дней - {get_price_med60}&Скажите, вам на какой срок оформить медкарту?&{show_medcard_menu}&Хорошо, тогда приступим к оформлению.&/me достаёт из своего медкейса пустую медкарту, ручку и печать {fraction_tag}&/me открывает пустую медкарту и начинает её заполнять, затем ставит печать {fraction_tag}&/me полностью заполнив медкарту убирает ручку и печать обратно в свой медкейс&/todo Вот ваша медкарта, берите*протягивая заполненную медкарту человеку напротив себя&/medcard {id} {get_medcard_status} {get_medcard_days} {get_medcard_price}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'recept', description = 'Выдача игроку рецептов',  text = 'Стоимость одного рецепта составляет {get_price_recept}&Скажите, сколько Вам требуется рецептов, после чего мы продолжим.&/n Внимание! В течение часа выдаётся максимум 5 рецептов!&{show_recept_menu}&Хорошо, сейчас я выдам вам рецепты.&/me достаёт из своего медкейса бланк для оформления рецептов и начинает его заполнять&/me ставит на бланк рецепта печать {fraction_tag}&/do Бланк успешно заполнен.&/todo Вот, держите!*передавая бланк рецепта человеку напротив&/recept {id} {get_recepts}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'ant', description = 'Выдача игроку антибиотиков',  text = 'Стоимость одного антибиотика составляет {get_price_ant}&Скажите, сколько Вам требуется антибиотиков, после чего мы продолжим.&/n Внимание! Вы можете купить от 1 до 20 антибиотиков за один раз!&{show_ant_menu}&Хорошо, сейчас я выдам вам антибиотики.&/me открывает свой медкейс и достаёт из него пачку антибиотиков, после чего закрывает медкейс&/do Антибиотики находятся в руках.&/todo Вот держите, употребляйте их строго по рецепту!*передавая антибиотики человеку напротив&/antibiotik {id} {get_ants}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'osm', description = 'Полный медосмотр игрока (РП)',  text = 'Хорошо, сейчас я проведу вам медосмотр.&Дайте мне вашу медкарту для проверки.&/n @{get_nick({id})}, введите /showmc {my_id}, чтобы показать мне медкарту.&{pause}&/me достаёт из медкейса стерильные перчатки и надевает их на руки&/do Перчатки на руках.&/todo Начнём медосмотр*улыбаясь.&Сейчас я проверю ваше горло, откройте рот и высуните язык.&/n Используйте /me открыл(-а) рот чтоб мы продолжили&{pause}&/me достаёт из медкейса фонарик и включив его осматривает горло человека напротив&Хорошо, можете закрывать рот, сейчас я проверю ваши глаза.&/me проверяет реакцию человека на свет, посветив фонарик в глаза&/do Зрачки глаз обследуемого человека сузились.&/todo Отлично*выключая фонарик и убирая его в медкейс&Такс, сейчас я проверю ваше сердцебиение, поэтому приподнимите верхнюю одежду!&{pause}&/me достаёт из медкейса стетоскоп и приложив его к груди человека проверяет сердцебиение&/do Сердцебиение в районе 65 ударов в минуту.&/todo С сердцебиением у вас всё в порядке*убирая стетоскоп обратно в медкейс&/me снимает со своих рук использованные перчатки и выбрасывает их&Ну что ж я могу вам сказать...&Со здоровьем у вас всё в порядке, вы свободны!', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'gd', description = 'Экстренный вызов (/godeath)',  text = '/me достаёт из кармана свой телефон и заходит в базу данных {fraction_tag}&/me просматривает информацию и включает навигатор к выбранному месту экстренного вызова&/godeath {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'exp', description = 'Выгнать игрока из больницы',  text = 'Вы больше не можете здесь находиться, я выгоняю вас из больницы!&/me схватив человека ведёт к выходу из больницы и закрывает за ним дверь&/expel {id} Н.П.Б.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'takeblood', description = 'Принять донора на Дне донорства', text = '/me достаёт из стерильного лотка жгут, спиртовую салфетку и вакуумную систему для забора крови, надевает перчатки&/do На столе перед донором лежит стерильный контейнер и бинт.&/me накладывает жгут выше локтевого сгиба, обрабатывает кожу антисептиком и аккуратно вводит иглу в вену&/do Кровь равномерно поступает в контейнер, индикатор наполнения медленно растёт.&/me извлекает иглу, прижимает к месту прокола ватный тампон, сгибает руку пациента и фиксирует повязку&/todo Отлично, теперь немного отдохните и выпейте сладкого чаю*передавая донору стакан воды и памятку&/takeblood {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'flucheck', description = 'Осмотр пациента на грипп', text = '/me достаёт из кармана медицинского халата одноразовые перчатки, фонарик и цифровой термометр, надевает перчатки&/do Перчатки надеты, термометр готов к измерению.&/me прикладывает термометр ко лбу пациента, просит открыть рот и осматривает слизистую горла с помощью фонарика&/do На дисплее термометра высвечиваются показания температуры тела.&/me прослушивает дыхание пациента с помощью стетоскопа и оценивает симптомы интоксикации&/todo Давайте посмотрим, что показывают результаты осмотра*сверяясь с первичными признаками недомогания&/flucheck {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'fluvaccine', description = 'Вакцинация от гриппа (в здании больницы)', text = '/me берёт из бокса ампулу с вакциной против гриппа, проверяет срок годности и набирает препарат в одноразовый шприц&/do Шприц с вакциной и спиртовая салфетка подготовлены к процедуре.&/me обрабатывает область плеча пациента антисептической салфеткой и делает внутримышечную инъекцию&/do Препарат введён, место укола заклеено стерильным пластырем.&/todo Прививка сделана, ближайшие полчаса лучше не перегружать организм*убирая использованный шприц в утилизационный лоток&/fluvaccine {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'fluheal', description = 'Лечение гриппа', text = '/me открывает медицинский кейс, достаёт жаропонижающие, противовирусные препараты и стакан чистой воды&/do Набор медикаментов для симптоматической и противовирусной терапии разложен на столе.&/me передаёт пациенту нужную дозировку лекарств и воды, контролирует приём и измеряет контрольные показатели&/do Состояние пациента стабилизируется, жар начинает спадать.&/todo Пейте больше тёплой жидкости и соблюдайте постельный режим*записывая данные о лечении в карту пациента&/fluheal {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'flurecept', description = 'Назначение курса противогриппозных таблеток', text = '/me берёт бланк рецепта и шариковую ручку, заполняет данные пациента, диагноз и схему приёма противовирусных препаратов&/do На бланке указаны дозировка, кратность приёма и длительность курса лечения.&/me проставляет на рецепте штамп медицинского учреждения и личную подпись врача&/todo Принимайте строго по инструкции и не прерывайте курс раньше срока*протягивая заполненный рецепт пациенту&/flurecept {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'flucall', description = 'Принять вызов НПС-носителя гриппа', text = '/me принимает входящий вызов на телефоне и фиксирует координаты пациента&/do В журнале вызовов отмечен новый адрес с пометкой о симптомах гриппа.&/todo Вызов принят, выдвигаюсь к указанной точке*подтверждая принятие вызова по связи&/flucall {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'flunpc', description = 'Лечение ближайшего НПС-носителя гриппа', text = '/me подходит к пациенту, достаёт из укладки экспресс-средства от гриппа и антисептик, надевает перчатки&/do Укладка открыта, необходимые препараты находятся под рукой.&/me проводит быстрый осмотр, даёт пациенту противовирусное средство и контролирует его самочувствие&/do Симптомы гриппа у пациента заметно ослабевают.&/todo Уже должно стать легче, берегите себя*убирая медикаменты обратно в укладку&/flunpc {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}'},
					{cmd = 'mh_grp1', description = 'Оказание первой помощи', text = '/me открыл{sex} медицинскую сумку и начал{sex} оказывать первую помощь пострадавшему', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'mh_grp2', description = 'Завершение оказания помощи', text = '/todo Все будет хорошо*убирая медикаменты обратно в сумку*', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
				},
				smi = {
					{cmd = 'ads', description = 'Открыть список объявлений',  text = '/newsredak', arg = '', enable = true, waiting = '2', bind = "[18,49]" },
					{cmd = 'zd', description = 'Приветствие игрока', text = 'Здравствуйте, я {my_ru_nick} - {fraction_rank} {fraction_tag}&Чем я могу Вам помочь?', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'go', description = 'Позвать игрока за собой', text = 'Хорошо {get_ru_nick({id})}, следуйте за мной.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'expel', description = 'Выгнать игрока из здания',  text = 'Вы больше не можете здесь находиться, я выгоняю вас из здания!&/me схватив человека ведёт к выходу из здания и закрывает за ним дверь&/expel {id} Н.П.Р.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'live_sobes', description = 'Собеседование', text = "/me нажимает на необходимые кнопки в аппаратуре, тем самым включает ее&/do Аппаратура включена и работает исправно.&/me проверяет на исправность аппаратуру и микрофон&/me берет наушники со столика и надевает их на свою голову&/todo Раз, раз, раз*стуча по микрофону.&/do Микрофон исправен и готов к работе.&/d [{fraction_tag}] - [СМИ]: Занимаю новостную волну.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/news [Собеседование]: Доброго времени суток, уважаемые граждане Штата!&/news [Собеседование]: С Вами - Я, {fraction_rank} - {my_ru_nick}.&/news [Собеседование]: Давно мечтали изменить свою жизнь в лучшую сторону?&/news [Собеседование]: Поставить новые и незапланированные цели?&/news [Собеседование]: Спешу Вас обрадовать! Ведь именно сейчас ...&/news [Собеседование]: ... проходит собеседование в Радиоцентр {fraction_tag}!&/news [Собеседование]: Что нужно иметь для прохождения собеседования?&/news [Собеседование]: Критерии очень просты, при себе необходимо иметь: ...&/news [Собеседование]: ... Паспорт, медкарту с отметкой Полностью здоров&/news [Собеседование]: Ведь именно у нас: Доброе и отзывчивое начальство ...&/news [Собеседование]: ... достойный карьерный рост и высокие зарплаты!&/news [Собеседование]: Заинтересовавшихся пройти собеседование ожидаем в ...&/news [Собеседование]: ... холле главного офиса {fraction_tag}.&/news [Собеседование]: А на этом наш эфир подходит к концу!&/news [Собеседование]: С Вами был - Я, {my_ru_nick}. До скорых встреч!&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/d [{fraction_tag}] - [СМИ]: Освобождаю новостную волну!&/me нажимает на необходимые клавиши и выходит из эфира, после чего отключает микрофон&/do Эфир окончен и микрофон отключен.&/me снимает с головы наушники и кладет их на место", arg = '', enable = true, waiting = '6', bind = "{}"},
					{cmd = 'live_mp1', description = 'Викторина "Столицы"', text = "/me нажимает на необходимые кнопки в аппаратуре, тем самым включает ее&/do Аппаратура включена и работает исправно.&/me проверяет на исправность аппаратуру и микрофон&/me берет наушники со столика и надевает их на свою голову&/todo Раз, раз, раз*стуча по микрофону.&/do Микрофон исправен и готов к работе.&/d [{fraction_tag}] - [СМИ]: Занимаю эфирную волну! Просьба не перебивать.&/news •°•°•°•° Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/news [Викторина]: Добрый день, уважаемые радиослушатели!&/news [Викторина]: У микрофона - {my_ru_nick}!&/news [Викторина]: Сегодня мы проведём - Столицы.&/news [Викторина]: Суть викторины такова: Я говорю вам страну, А вы мне её столицу.&/news [Викторина]: Ответы присылать на номер студии, его вы можете найти...&/news [Викторина]: ...в своём телефоне, в разделе: Контакты.&/news [Викторина]: Призовой фонд сегодня составляет целый 1 миллион долларов!&/news [Викторина]: Ну что же, давайте начинать.&/news [Викторина]: Открывает сегодняшний марафон стран поистине прекрасное государство.&/news [Викторина]: Страна, которая подарила миру необычную поп-культуру. И это...&/news [Викторина]: ...Республика Корея. Или как её называют еще - Южная Корея.&{pause}&/news [Викторина]: Стоп! Наша студия получила правильный ответ.&/news [Викторина]: Правильный ответ - Сеул...&/news [Викторина]: ...густонаселённый город с миллионом развлечений на любой вкус.&/news [Викторина]: Первый правильный ответ мы получили от гражданина...&{pause}&/news [Викторина]: Продолжаем. Следующее Государство известно во всём мире как страна футбола...&/news [Викторина]: ...и самбы - Бразилия.&{pause}&/news [Викторина]: Стоп!&/news [Викторина]: Как бы абсурдно это ни звучало, столица страны Бразилия - Бразилиа.&/news [Викторина]: Ответов было много... Но самым быстрым оказался гражданин...&{pause}&/news [Викторина]: Большую часть следующего государства занимают труднопроходимые джунгли...&/news [Викторина]: Я говорю о Вьетнаме.&{pause}&/news [Викторина]: На студию поступил правильный ответ!&/news [Викторина]: Столицей Вьетнама является город Ханой.&/news [Викторина]: Правильный ответ нам дал гражданин...&{pause}&/news [Викторина]: Вы, уважаемый радиослушатель, и правда не прогуливали географию в школе.&/news [Викторина]: Именно в этой стране находится действующий вулкан 'Кракатау'.&/news [Викторина]: ...Индонезия.&{pause}&/news [Викторина]: Стоп!&/news [Викторина]: И... Правильный ответ... Джакарта.&/news [Викторина]: Город контрастов, в котором переплелись разные языки и культуры...&/news [Викторина]: ...богатство и бедность.&/news [Викторина]: Уверен с этим городом знаком наш слушатель под именем...&{pause}&/news [Викторина]: Ведь именно он и дал правильный ответ!&/news [Викторина]: Густые леса, скалистые острова, горнолыжные курорты. Это всё про...&/news [Викторина]: ...страну - Финляндия.&{pause}&/news [Викторина]: Стоп! Наша студия получила правильный ответ.&/news [Викторина]: Правильным ответом является - Хельсинки! И этот ответ дал житель штата с именем...&{pause}&/news [Викторина]: Больше всего об этой стране знают лыжники и сноубордисты...&/news [Викторина]: ...Австрия.&/news [Викторина]: На студию поступил правильный ответ!&/news [Викторина]: Любой разговор об Австрии всегда сводится к ее столице, и неспроста.&/news [Викторина]: Ведь 'Вена' - крупнейший культурно-исторический центр Европы.&/news [Викторина]: Первым правильный ответ в студию прислал гражданин с именем...&{pause}&/news [Викторина]: Итак, сейчас я озвучу победителя нашей викторины, вы готовы?&{pause}&/news [Викторина]: Просим победителя приехать к нам за наградой...&/news [Викторина]: На этом наша викторина окончена, спасибо всем вам за участие!&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/d [{fraction_tag}] - [СМИ]: Освобождаю эфирную волну!&/me нажимает на необходимые клавиши и выходит из эфира, после чего отключает микрофон&/do Эфир окончен и микрофон отключен.&/me снимает с головы наушники и кладет их на место", arg = '', enable = true, waiting = '6', bind = "{}"},
					{cmd = 'live_mp2', description = 'Викторина "Математика"', text = "/me нажимает на необходимые кнопки в аппаратуре, тем самым включает ее&/do Аппаратура включена и работает исправно.&/me проверяет на исправность аппаратуру и микрофон&/me берет наушники со столика и надевает их на свою голову&/todo Раз, раз, раз*стуча по микрофону.&/do Микрофон исправен и готов к работе.&/d [{fraction_tag}] - [СМИ]: Занимаю эфирную волну.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/news [Викторина]: Добрый день, уважаемые радиослушатели!&/news [Викторина]: У микрофона - {my_ru_nick}!&/news [Викторина]: Сегодня мы проведём викторину - Математика.&/news [Викторина]: Суть викторины: Я говорю вам примеры, а вы мне ответы на них.&/news [Викторина]: В примерах могут использоваться такие операторы, как...&/news [Викторина]: ...сложение +, умножение *, вычитание -, деление /.&/news [Викторина]: Ответы присылать на номер студии, его вы можете найти...&/news [Викторина]: ...в своём телефоне, в разделе: Контакты.&/news [Викторина]: Призовой фонд сегодня составляет аж целых 500.000!&/news [Викторина]: Ну что же, давайте начинать.&/news [Викторина]: Первый пример...&/news [Викторина]: ... '3 + 3 * 3'.&{pause}&/news [Викторина]: Стоп! На студию поступил верный ответ.&/news [Викторина]: Правильный ответ - '12'.&/news [Викторина]: Верный ответ нам дал гражданин с именем ...&{pause}&/news [Викторина]: Мы только начинаем разгоняться...&/news [Викторина]: ... '66 - 44 + 1'.&{pause}&/news [Викторина]: Стоп!&/news [Викторина]: Корректным ответом является - '23'.&/news [Викторина]: Первый правильный ответ мы получили от гражданина ...&{pause}&/news [Викторина]: Следующий пример...&/news [Викторина]: ... '35 + 75'.&/news [Викторина]: И... У нас есть корректный ответ!&/news [Викторина]: Итак, правильный ответ '110', и мы получили этот ответ от гражданина ...&{pause}&/news [Викторина]: Без лишних слов, следующий пример...&/news [Викторина]: ... '25 - 28 + 1'.&{pause}&/news [Викторина]: Стоп!&/news [Викторина]: Не ожидали отрицательных чисел в ответе? Правильный ответ - '-2'.&/news [Викторина]: Этот ответ нам подарил гражданин с именем ...&{pause}&/news [Викторина]: Давайте добавим разнообразия. Я загадаю пример при помощи...&/news [Викторина]: ...римских чисел. Ответ должен быть в виде римского числа!&/news [Викторина]: ... 'X - IV'.&{pause}&/news [Викторина]: Стоп! На студию поступил правильный ответ!&/news [Викторина]: Корректным ответом является - 'VI'.&/news [Викторина]: Самым быстрым был гражданин ...&{pause}&/news [Викторина]: Опять римские числа.&/news [Викторина]: ... 'XV - VIII'.&{pause}&/news [Викторина]: Стоп!&/news [Викторина]: 'VII' - верный ответ.&/news [Викторина]: Этот ответ нам подарил гражданин штата -&{pause}&/news [Викторина]: И... Последний пример с римскими числами на сегодня.&/news [Викторина]: ... 'XII - III'.&{pause}&/news [Викторина]: Стоп! Наша студия получила правильный ответ.&/news [Викторина]: Верный ответ - 'IX'. А первый ответчик - гражданин ...&{pause}&/news [Викторина]: Итак, сейчас я озвучу победителя нашей викторины, вы готовы?&{pause}&/news [Викторина]: Просим победителя приехать к нам за наградой...&/news [Викторина]: На этом наша викторина окончена, спасибо всем вам за участие!&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/d [{fraction_tag}] - [СМИ]: Освобождаю эфирную волну!&/me нажимает на необходимые клавиши и выходит из эфира, после чего отключает микрофон&/do Эфир окончен и микрофон отключен.&/me снимает с головы наушники и кладет их на место", arg = '', enable = true, waiting = '6', bind = "{}"},
					{cmd = 'live_weather1', description = 'Прогноз погоды (утренний дождь)', text = "/me нажимает на необходимые кнопки в аппаратуре, тем самым включает ее&/do Аппаратура включена и работает исправно.&/me проверяет на исправность аппаратуру и микрофон&/me берет наушники со столика и надевает их на свою голову&/todo Раз, раз, раз*стуча по микрофону.&/do Микрофон исправен и готов к работе.&/d [{fraction_tag}] - [СМИ]: Занимаю новостную волну.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/news Доброе утро, уважаемые радиослушатели!&/news У микрофона {fraction_rank} - {my_ru_nick}.&/news Сегодняшний день начался с пасмурной погоды и дождя.&/news Синоптики сообщают, что осадки продлятся до полудня, так что не забудьте взять зонт!&/news Ветер северо-западный, умеренный, но может усиливаться порывами до 15 м/c.&/news Температура воздуха +16°C, однако ощущается как +13°C.&/news Внимание водителям: дороги могут быть скользкими, соблюдайте дистанцию!&/news Ближе к обеду тучи начнут рассеиваться, а дождь прекратится.&/news А пока держитесь теплее и не забывайте наслаждаться свежестью после дождя!&/news На этом наш утренний прогноз погоды завершается.&/news С вами был {fraction_rank} - {my_ru_nick}.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/d [{fraction_tag}] - [СМИ]: Освобождаю новостную волну!&/me нажимает на необходимые клавиши и выходит из эфира, после чего отключает микрофон&/do Эфир окончен и микрофон отключен.&/me снимает с головы наушники и кладет их на место", arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'live_weather2', description = 'Прогноз погоды (дневной)', text = "/me нажимает на необходимые кнопки в аппаратуре, тем самым включает ее&/do Аппаратура включена и работает исправно.&/me проверяет на исправность аппаратуру и микрофон&/me берет наушники со столика и надевает их на свою голову&/todo Раз, раз, раз*стуча по микрофону.&/do Микрофон исправен и готов к работе.&/d [{fraction_tag}] - [СМИ]: Занимаю новостную волну.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/news Добрый день, дорогие радиослушатели!&/news У микрофона {fraction_rank} - {my_ru_nick}.&/news Сейчас самое время узнать, какая погода ждёт нас днём.&/news Температура воздуха в данный момент составляет +22°C, солнечно, но возможна переменная облачность.&/news Ветер южный, слабый, около 5 м/с, комфортные условия для прогулок.&/news Осадков не ожидается, но к вечеру возможны лёгкие порывы ветра.&/news Если планировали провести день на свежем воздухе — отличная возможность!&/news На этом наш дневной прогноз завершается.&/news С вами был {fraction_rank} - {my_ru_nick}. До скорых встреч!&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/d [{fraction_tag}] - [СМИ]: Освобождаю новостную волну!&/me нажимает на необходимые клавиши и выходит из эфира, после чего отключает микрофон&/do Эфир окончен и микрофон отключен.&/me снимает с головы наушники и кладет их на место", arg = '', enable = true, waiting = '6', bind = "{}"},
					{cmd = 'live_weather3', description = 'Прогноз погоды (вечерний торнадо)', text = "/me нажимает на необходимые кнопки в аппаратуре, тем самым включает ее&/do Аппаратура включена и работает исправно.&/me проверяет на исправность аппаратуру и микрофон&/me берет наушники со столика и надевает их на свою голову&/todo Раз, раз, раз*стуча по микрофону.&/do Микрофон исправен и готов к работе.&/d [{fraction_tag}] - [СМИ]: Занимаю новостную волну.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/news Добрый вечер, дорогие радиослушатели!&/news У микрофона {fraction_rank} - {my_ru_nick}.&/news И в нашем вечернем эфире речь пойдёт о прогнозе погоды.&/news Сейчас я вам зачитаю, что говорят нам наши синоптики...&/news В 21:52 предполагается песчаная буря, которая продлится всего несколько минут.&/news В связи с этим просим вас остаться дома и плотно закрыть окна и двери.&/news Также в районе Паломино Крит замечено торнадо.&/news Призываем Вас избегать поездок в этот район Штата.&/news И уже в 22:10 нас ожидает спокойная, ночная погода.&/news Но не стоит так сильно радоваться, ближе к ночи чередование спокойной погоды и песчаной бури продолжится.&/news С чем это связано - неизвестно! Но мы попытаемся уведомить Вас об изменениях как можно скорее.&/news А на этом наш эфир подходит к концу.&/news С вами был {fraction_rank} - {my_ru_nick}.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/d [{fraction_tag}] - [СМИ]: Освобождаю новостную волну!&/me нажимает на необходимые клавиши и выходит из эфира, после чего отключает микрофон&/do Эфир окончен и микрофон отключен.&/me снимает с головы наушники и кладет их на место", arg = '', enable = true, waiting = '6', bind = "{}"},
					{cmd = 'live_int1', description = 'Интервью (начало)', text = "/me нажимает на необходимые кнопки в аппаратуре, тем самым включает ее&/do Аппаратура включена и работает исправно.&/me проверяет на исправность аппаратуру и микрофон&/me берет наушники со столика и надевает их на свою голову&/todo Раз, раз, раз*стуча по микрофону.&/do Микрофон исправен и готов к работе.&/d [{fraction_tag}] - [СМИ]: Занимаю эфирную волну.&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/news [Интервью]: Здравствуйте, уважаемые радиослушатели!&/news [Интервью]: У микрофона - {my_ru_nick}!&/news [Интервью]: Сегодня у нас в гостях особый гость на интервью...&/news [Интервью]: Возможно многие из вас даже знают его, итак, наш гость это ...", arg = '', enable = true, waiting = '6', bind = "{}"},
					{cmd = 'live_int2', description = 'Интервью (конец)', text = "/news [Интервью]: И наш эфир к сожалению подходит к концу.&/news [Префикс]: С вами был Я - {my_ru_nick}.&/news [Интервью]: До свидания, штат! Не переключайтесь!&/news •°•°•°•°• Музыкальная заставка радиостанции {fraction_tag} •°•°•°•°•&/d [{fraction_tag}] - [СМИ]: Освобождаю эфирную волну!&/me нажимает на необходимые клавиши и выходит из эфира, после чего отключает микрофон&/do Эфир окончен и микрофон отключен.&/me снимает с головы наушники и кладет их на место", arg = '', enable = true, waiting = '6', bind = "{}"},
				},
				fd = {
					{cmd = 'zd', description = 'Приветствие игрока', text = 'Здравствуйте, я {my_ru_nick} - {fraction_rank} {fraction_tag}&Чем я могу Вам помочь?', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'doklad_fires_togo', description = 'Доклад: Выезд на пожар', text = '/r Докладывает {my_doklad_nick}, выехал{sex} на {get_fire_location} {get_fire_lvl} степени опасности&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_fires_here', description = 'Доклад: Прибытие на пожар', text = '/r Докладывает {my_doklad_nick}, прибыл{sex} на место пожара {get_fire_lvl} степени опасности!&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_fires_fire', description = 'Доклад: Ликвидация очагов возгорания', text = '/r Докладывает {my_doklad_nick}, все очаги возгорания пожара {get_fire_lvl} степени опасности ликвидированы!&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_fires_stretcher', description = 'Доклад: Пострадавший на носилки', text = '/r Докладывает {my_doklad_nick}, погрузил{sex} пострадавшего на носилки, отношу в палатку.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_fires_npc_save', description = 'Доклад: Оказание помощи пострадавшему', text = '/r Докладывает {my_doklad_nick}, пострадавшему успешно оказана помощь!&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_fires_finished', description = 'Доклад: Полная ликвидация пожара', text = '/r Докладывает {my_doklad_nick}, пожар {get_fire_lvl} степени опасности полностью устранён!&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_fires_tent', description = 'Доклад: Уборка палатки', text = '/r Докладывает {my_doklad_nick}, убрал{sex} палатку с места происшествия.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
				},
				lc = {
					{cmd = 'zd', description = 'Приветствие игрока', text = 'Здравствуйте, я {my_ru_nick} - {fraction_rank} {fraction_tag}&Чем я могу Вам помочь? Если нужна лицензия - скажите тип и срок', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'go', description = 'Позвать игрока за собой', text = 'Хорошо {get_ru_nick({id})}, следуйте за мной.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'gl', description = 'Выдача лицензии игроку', text = '/me взял{sex} со стола бланк на получение лицензии и заполнил{sex} его&/do Спустя некоторое время бланк на получение лицензии был заполнен.&/me распечатав лицензию передал{sex} её человеку напротив&/givelicense {id}&Вот ваша лицензия, всего Вам хорошего!', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'prices', description = 'Ознакомить игрока с ценами', text = '/todo Сейчас я скажу вам цены на лицензии*доставая из-под стойки бланк с ценами&/do Бланк с ценами всех лицензий в руках.&/me подвинул{sex} бланк поближе к себе и начал{sex} читать цены&На автомобиль: 1 месяц - {get_price_avto1}, 2 месяца - {get_price_avto2}, 3 месяца - {get_price_avto3}&На мото: 1 месяц - {get_price_moto1}, 2 месяца - {get_price_moto2}, 3 месяца - {get_price_moto3}&На водный: 1 месяц - {get_price_swim1}, 2 месяца - {get_price_swim2}, 3 месяца - {get_price_swim3}&На полёты: 1 месяц - {get_price_fly1}&На оружие: 1 месяц - {get_price_gun1}, 2 месяца - {get_price_gun2}, 3 месяца - {get_price_gun3}&На охоту: 1 месяц - {get_price_hunt1}, 2 месяца - {get_price_hunt2}, 3 месяца - {get_price_hunt3}&На рыбалку: 1 месяц - {get_price_fish1}, 2 месяца - {get_price_fish2}, 3 месяца - {get_price_fish3}&На клады: 1 месяц - {get_price_klad1}, 2 месяца - {get_price_klad2}, 3 месяца - {get_price_klad3}&На такси: 1 месяц - {get_price_taxi1}, 2 месяца - {get_price_taxi2}, 3 месяца - {get_price_taxi3}&На механика: 1 месяц - {get_price_mexa1}, 2 месяца - {get_price_mexa2}, 3 месяца - {get_price_mexa3}&/todo Вот такие у нас цены*убирая бланк с ценами', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'medka', description = 'Запросить медкарту для проверки', text = 'Чтобы получить эту лицензию, покажите мне вашу медкарту&/n @{get_nick({id})}, введите команду /showmc {my_id}, чтобы показать мне медкарту', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'exp', description = 'Выгнать игрока из ЦЛ',  text = 'Вы больше не можете здесь находиться, я выгоняю вас из ЦЛ!&/me схватив человека ведёт к выходу из ЦЛ и закрывает за ним дверь&/expel {id} Н.П.Ц.Л.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'doklad_post_start', description = 'Доклад: Заступить на пост', text = '/r Докладывает {my_doklad_nick}. Заступаю на пост {get_post_name}, состояние {get_post_code}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post', description = 'Доклад: Состоянии поста', text = '/r Докладывает {my_doklad_nick}. Пост: {get_post_name}, состояние {get_post_code}&/r Нахожусь на посту уже {get_post_format_time}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post_stop', description = 'Доклад: Покинуть пост', text = '/r {my_doklad_nick} на CONTROL. Пост: {get_post_name}, состояние {get_post_code}.&/r Освобождаю пост! Простоял{sex} на посту: {get_post_format_time}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
				},
				ins = {
					{cmd = 'zd', description = 'Приветствие игрока', text = 'Здравствуйте, я {my_ru_nick} - {fraction_rank} {fraction_tag}&Чем я могу Вам помочь? Если нужна лицензия - скажите тип и срок', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'go', description = 'Позвать игрока за собой', text = 'Хорошо {get_ru_nick({id})}, следуйте за мной.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'ins', description = 'Предложить доп. услуги',  text = 'Я могу оформить "Семейный сертификат" или "Пенсионное страхование"&Что вам нужно? Страхование для депозита, сертификат для выплат&/insurance {id}&/me достаёт нужные бумаги для оформления и передаёт их человеку напротив', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'exp', description = 'Выгнать игрока из СТК',  text = 'Вы больше не можете здесь находиться, я выгоняю вас из СТК!&/me схватив человека ведёт к выходу из СТК и закрывает за ним дверь&/expel {id} Н.П.С.К.', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
				},
				gov = {		
					{cmd = 'zd', description = 'Приветствие игрока', text = 'Здравствуйте, я {my_ru_nick} - {fraction_rank} {fraction_tag}&Чем я могу Вам помочь?', arg = '{id}', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'go', description = 'Позвать игрока за собой', text = 'Хорошо {get_ru_nick({id})}, следуйте за мной.', arg = '{id}', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'visit', description = 'Показать визитку адвоката',  text = '/me вытащил{sex} из нагрудного кармана визитку адвоката&/do На визитке написано: "{my_ru_nick}, адвокат штата".&/showvisit {id}', arg = '{id}', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'freely', description = 'Предложить услуги адвоката',  text = '/do Папка с документами находится в левой руке.&/me открыв папку, вытащил{sex} из неё бланк для освобождения заключённого&/me достав из кармана ручку, заполнил{sex} документ и передал{sex} человеку напротив&/todo Впишите сюда свои данные и поставьте подпись снизу*передавая лист с ручкой&/free {id} 500000', arg = '{id}', enable = true, waiting = '2'},
					{cmd = 'visa', description = 'Выдать рабочую визу для VC',  text = 'Стоимость услуги составляет 600 тысяч. Вы согласны?&Если да, то приступаем к оформлению&{pause}&/do Бланк для оформления визы находится в кармане.&/me засунув руку в карман, взял{sex} бланк, после чего протянул{sex} его человеку напротив&/todo Впишите сюда Ваши данные и поставьте подпись снизу*протягивая лист с ручкой&/givevisa {id}', arg = '{id}', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'tsr', description = 'Оповещение ТСР про прибытие',  text = '/d [Пра-во] - [ТСР] Заезжаю на вашу территорию для оказания адвокатских услуг!', arg = '', enable = true, waiting = '2'},
					{cmd = 'car', description = 'Превратить личное т/с в сертификат', text = 'Перед тем, как начать, попрошу полностью опустошить багажник и снять весь тюнинг&А также убедиться, что пробег меньше либо равен 200 км&Если Вы все сделали, то можем приступать&{pause}&Окей, приступаем&/do Бланк для получения сертификата находится в кармане.&/me засунув руку в карман, взял{sex} бланк, после чего протянул{sex} его человеку напротив&/todo Впишите сюда Ваши данные и поставьте подпись снизу*протягивая лист с ручкой&/givepass {id}', arg = '{id}', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'wed', description = 'Заключение брака',  text = 'Добрый день, уважаемые новобрачные и гости!&Уважаемые невеста и жених!&Сегодня - самое прекрасное и незабываемое событие в вашей жизни.&Создание семьи – это начало доброго союза двух любящих сердец.&С этого дня вы пойдёте по жизни рука об руку, вместе переживая и радость счастливых дней, и огорчения.&Создавая семью, вы добровольно приняли на себя великий долг друг перед другом и перед будущим ваших детей.&Перед началом регистрации прошу вас ещё раз подтвердить, является ли ваше решение стать супругами, создать семью&{pause}&С вашего взаимного согласия, выраженного в присутствии свидетелей, ваш брак регистрируется.&Прошу вас в знак любви и преданности друг другу обменяться обручальными кольцами.&/wedding {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2'},
					{cmd = 'pass', description = 'Исправить дату рождения в паспорте',  text = '/do Бланк для замены информации в паспорте находится в кармане.&/me засунув руку в карман, взял{sex} бланк, после чего протянул{sex} его человеку напротив&/todo Впишите сюда новую дату и поставьте подпись снизу*протягивая лист с ручкой&/givepass {id}', arg = '{id}', enable = true, waiting = '2'},	
					{cmd = 'givesocial', description = 'Выдать соц.жильё новичку',  text = '/me взял{sex} документы на Социальное Жильё у {get_ru_nick({id})} для подписания&/do Документы в руках.&/me достал{sex} ручку из правого кармана пиджака, затем подписал{sex} документ&/do Документ на Социальное Жильё подписан.&/me передал{sex} подписанные документы на Соц.Жильё {get_ru_nick({id})}&/givesocial {id}', arg = '{id}', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'frisk', description = 'Обыск (7+)', text = '/do Перчатки находятся в кармане.&/me взял{sex} перчатки из кармана и надел{sex} их&/do Перчатки надеты.&/me начал нащупывать человека напротив&/frisk {id}&/me полностью прощупав человека убрал{sex} перчатки обратно в карман', arg = '{id}', enable = false, waiting = '2' },
					{cmd = 'gwarn', description = 'Выдать спецвыговор (8+)',  text = '/do КПК находится на поясном держателе.&/me берёт в руки свой КПК и включает его&/me открыв базу данных {fraction_tag} переходит в раздел управление сотрудниками других организаций&/me открывает дело нужного сотрудника и вносит в него изменения&/do Изменения успешно сохранены.&/gwarn {id} {arg}&/me выходит из базы данных {fraction_tag} и выключив КПК убирает его на поясной держатель', arg = '{id} {arg}', enable = false, waiting = '2', bind = "{}"},
					{cmd = 'ungwarn', description = 'Снять спецвыговор (8+)',  text = '/do КПК находится на поясном держателе.&/me берёт в руки свой КПК и включает его&/me открыв базу данных {fraction_tag} переходит в раздел управление сотрудниками других организаций&/me открывает дело нужного сотрудника и вносит в него изменения&/do Изменения успешно сохранены.&/ungwarn {id}&/me выходит из базы данных {fraction_tag} и выключив КПК убирает его на поясной держатель', arg = '{id} {arg}', enable = false, waiting = '2', bind = "{}"},
					{cmd = 'exp', description = 'Выгнать игрока из правительства',  text = 'Вы больше не можете здесь находиться, я выгоняю вас из Мэрии!&/me схватив человека ведёт к выходу из мэрии и закрывает за ним дверь&/expel {id} Н.П.П.', arg = '{id}', enable = true, waiting = '2', in_fastmenu = true},
					{cmd = 'doklad_post_start', description = 'Доклад: Заступить на пост', text = '/r Докладывает {my_doklad_nick}. Заступаю на пост {get_post_name}, состояние {get_post_code}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post', description = 'Доклад: Состоянии поста', text = '/r Докладывает {my_doklad_nick}. Пост: {get_post_name}, состояние {get_post_code}&/r Нахожусь на посту уже {get_post_format_time}&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
					{cmd = 'doklad_post_stop', description = 'Доклад: Покинуть пост', text = '/r {my_doklad_nick} на CONTROL. Пост: {get_post_name}, состояние {get_post_code}.&/r Освобождаю пост! Простоял{sex} на посту: {get_post_format_time}.&{screenshot}', arg = '', enable = true, waiting = '2', bind = "{}", in_fastmenu = false},
				},
				judge = {		
					{cmd = 'ud', description = 'Показать удостоверение', text = '/do В кармане пиджака лежит удостоверение.&/me сунул{sex} руку в карман и достал{sex} удостоверение&/todo Ознакомьтесь*показав удостоверение человеку напротив&/do Обложка «Судейская коллегия штата Сан-Сити».&/do «J2025 - <{my_ru_nick}> - Судья штата».', arg = '', enable = true, waiting = '2'},
				},
				mafia = {
					{cmd = 'tie', description = 'Связать жертву', text = '/me достаёт верёвку из кармана&/tie {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'untie', description = 'Развязать жертву', text = '/me достаёт нож из крепления на бедре&/untie {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'lead', description = 'Вести жертву за собой', text = '/todo Иди за мной*жестом указывая направление&/lead {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'unlead', description = 'Прекратить вести жертву', text = '/todo Стой здесь*указывая на место рядом&/unlead {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'gag', description = 'Заткнуть рот жертве тряпкой', text = '/me достаёт кляп из поясной сумки&/gag {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'ungag', description = 'Вытащить тряпку изо рта жертвы', text = '/ungag {id}&/todo Говори*наклоняясь ближе к человеку', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'bag', description = 'Надеть пакет на голову жертвы', text = '/me достаёт сложенный мешок из кармана и разворачивает его&/bag {id}', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'unbag', description = 'Снять пакет с головы жертвы', text = '/unbag {id}&/todo Смотри на меня*вставая напротив человека', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
					{cmd = 'inc', description = 'Затолкать жертву в фургон', text = '/me открывает двери фургона&/incar {id} 3', arg = '{id}', enable = true, waiting = '2', bind = '{}', in_fastmenu = true},
				},
				ghetto = {}
			},
			fraction_manage = {
				my = {},
				goss = {
					{cmd = 'spcar', description = 'Спавн т/с фракции', text = '/rb Внимание! Через 15 секунд будет спавн транспорта организации.&/rb Займите транспорт, иначе он будет заспавнен.&{wait(13000)}&{lmenu_spcar}', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'inv', description = 'Принятие игрока в организацию', text = '/do В кармане есть связка с ключами от раздевалки.&/me достаёт из кармана один ключ из связки ключей от раздевалки&/todo Возьмите, это ключ от нашей раздевалки*передавая ключ человеку напротив&/invite {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true  },
					{cmd = 'sr', description = 'Продажа ранга (частные)', text = '{sellrank({id})}&/me достаёт документы на подпись и передаёт их человеку напротив&', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true },
					{cmd = 'rp', description = 'Выдача сотруднику /fractionrp', text = '/fractionrp {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'gr', description = 'Повышение/понижение сотрудника', text = '{show_rank_menu}&/me достаёт из кармана свой телефон и заходит в базу данных {fraction_tag}&/me изменяет информацию о сотруднике {get_ru_nick({id})} в базе данных {fraction_tag}&/me выходит из базы данных и убирает телефон обратно в карман&/giverank {id} {get_rank}&/r Сотрудник {get_ru_nick({id})} получил новую должность!', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'vize', description = 'Управление Vice City визой сотрудника', text = '/me достаёт из кармана свой телефон и заходит в базу данных {fraction_tag}&/me изменяет информацию о сотруднике {get_ru_nick({id})} в базе данных {fraction_tag}&/me выходит из базы данных и убирает телефон обратно в карман&{lmenu_vc_vize}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'cjob', description = 'Посмотреть успешность сотрудника', text = '/checkjobprogress {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},	
					{cmd = 'fmutes', description = 'Выдать мут сотруднику (10 min)', text = '/fmutes {id} Н.У.&/r Сотрудник {get_ru_nick({id})} лишился права использовать рацию на 10 минут!', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true },
					{cmd = 'funmute', description = 'Снять мут сотруднику', text = '/funmute {id}&/r Сотрудник {get_ru_nick({id})} теперь может пользоваться рацией!', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'vig', description = 'Выдача выговора сотруднику', text = '/me достаёт из кармана свой телефон и заходит в базу данных {fraction_tag}&/me изменяет информацию о сотруднике {get_ru_nick({id})} в базе данных {fraction_tag}&/me выходит из базы данных и убирает телефон обратно в карман&/fwarn {id} {arg}&/r Сотруднику {get_ru_nick({id})} выдан выговор! Причина: {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'unvig', description = 'Снятие выговора сотруднику', text = '/me достаёт из кармана свой телефон и заходит в базу данных {fraction_tag}&/me изменяет информацию о сотруднике {get_ru_nick({id})} в базе данных {fraction_tag}&/me выходит из базы данных и убирает телефон обратно в карман&/unfwarn {id}&/r Сотруднику {get_ru_nick({id})} был снят выговор!', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true},
					{cmd = 'unv', description = 'Увольнение игрока из фракции', text = '/me достаёт из кармана свой телефон и заходит в базу данных {fraction_tag}&/me изменяет информацию о сотруднике {get_ru_nick({id})} в базе данных {fraction_tag}&/me выходит из базы данных и убирает свой телефон обратно в карман&/uninvite {id} {arg}&/r Сотрудник {get_ru_nick({id})} был уволен по причине: {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'point', description = 'Установить метку для сотрудников', text = '/r Срочно выдвигайтесь ко мне, отправляю вам координаты...&/point', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'govka', description = 'Собеседование по госволне', text = '/d [{fraction_tag}] - [Всем]: Занимаю государственную волну, просьба не перебивать!&/gov [{fraction_tag}]: Доброго времени суток, уважаемые жители нашего штата!&/gov [{fraction_tag}]: Сейчас проходит собеседование в организацию {fraction}&/gov [{fraction_tag}]: Для вступления вам нужно иметь документы и приехать к нам в холл.&/d [{fraction_tag}] - [Всем]: Освобождаю  государственную волну, спасибо, что не перебивали.', arg = '', enable = true, waiting = '2', bind = "{}"},
				},
				goss_fbi = {
					{cmd = 'demoute', description = 'Уволить госслужащего',  text = '/do КПК находится на поясном держателе.&/me берёт в руки свой КПК и включает его&/me заходит в базу данных {fraction_tag} и переходит в раздел управление сотрудниками других организаций&/me открывает дело нужного сотрудника и вносит в него изменения&/do Изменения успешно сохранены.&/demoute {id} {arg}&/me выходит из базы данных {fraction_tag} и выключив КПК убирает его на поясной держатель', arg = '{id} {arg}', enable = false, waiting = '2', bind = "{}"},
				},
				goss_prison = {
					{cmd = 'unpunish', description = 'Выпуск заключенных из ТСР', text = '/me лёгкими движениями рук берёт дело заключённого с полки, кладёт его на стол&/do На столе лежит ручка и печать.&/me лёгким движением правой руки берёт ручку, заполняет поле в деле заключённого&/me лёгкими движениями рук кладёт ручку на стол, берёт печать и ставит её в деле&/me лёгкими движениями рук ставит печать на стол, после чего закрывает дело&Ваш срок укорочен, возвращайтесь в камеру и ожидайте ...&... транспортировки до ближайшего населённого пункта.&/unpunish {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2'},
					{cmd = 'rj', description = 'Реклама УДО', text = '/rjail Доброго времени суток заключенные.&/rjail В данный момент Вы можете покинуть тюрьму досрочно, через кабинет начальства тюрьмы.&/rjail Обратите внимание, УДО (условно досрочное освобождение) платное!&/rjail Спасибо за внимание.', arg = '', enable = true, waiting = '2'}
				},
				goss_gov = {
					{cmd = 'lic', description = 'Выдать лицензию адвоката', text = '/do Бланк для выдачи лицензии находится под столом.&/me засунув руку под стол, взял{sex} бланк, после чего заполнил{sex} его нужной информацией&/todo Впишите сюда Ваши данные и поставьте подпись снизу*передавая бланк и ручку&/givelicadvokat {id}', arg = '{id}', enable = true, waiting = '2', },
					{cmd = 'demoute', description = 'Уволить госслужащего',  text = '/do КПК находится на поясном держателе.&/me берёт в руки свой КПК и включает его&/me заходит в базу данных {fraction_tag} и переходит в раздел управление сотрудниками других организаций&/me открывает дело нужного сотрудника и вносит в него изменения&/do Изменения успешно сохранены.&/demoute {id} {arg}&/me выходит из базы данных {fraction_tag} и выключив КПК убирает его на поясной держатель', arg = '{id} {arg}', enable = false, waiting = '2', bind = "{}"},
				},
				mafia = {
					{cmd = 'spcar', description = 'Спавн и заправка т/с фракции', text = '/fb Внимание! Через 15 секунд будет спавн и заправка тс организации.&/fb Займите транспорт, иначе он будет заспавнен.&{wait(13000)}&{lmenu_spcar}', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'inv', description = 'Принятие игрока в мафию', text = '/do В кармане есть связка с ключами от раздевалки.&/me достаёт из кармана один ключ из связки ключей от раздевалки&/todo Возьмите, это ключ от нашей раздевалки*передавая ключ человеку напротив&/invite {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'sr', description = 'Продажа ранга (частные)', text = '{sellrank({id})}&/me достаёт документы на подпись и передаёт их человеку напротив&', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true },
					{cmd = 'rp', description = 'Выдача /fractionrp', text = '/fractionrp {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'gr', description = 'Повышение/понижение сотрудника', text = '{show_rank_menu}&/todo Вот тебе новая форма!*протягивая форму человеку напротив &/giverank {id} {get_rank}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'fmutes', description = 'Выдать мут (10 min)', text = '/fmutes {id} Подумай о своём поведении', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'funmute', description = 'Снять мут', text = '/funmute {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'vig', description = 'Выдача выговора', text = '/f {get_ru_nick({id})}, ты провинился(-лась) в {arg}!&/fwarn {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'unvig', description = 'Снятие выговора', text = '/f {get_ru_nick({id})}, ты прощён(-а)!&/unfwarn {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'unv', description = 'Увольнение игрока', text = '/me забирает организационную форму у человека&/uninvite {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'point', description = 'Установить метку для сотрудников', text = '/f Срочно выдвигайтесь ко мне, отправляю вам координаты...&/point', arg = '', enable = true, waiting = '2', bind = "{}"},
				},
				ghetto = {
					{cmd = 'spcar', description = 'Спавн и заправка т/с фракции', text = '/fb Внимание! Через 15 секунд будет спавн и заправка тс организации.&/fb Займите транспорт, иначе он будет заспавнен.&{wait(13000)}&{lmenu_spcar}', arg = '', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'inv', description = 'Инвайт', text = '/todo Бери, это теперь твоя*протягивая бандану человеку напротив.&/invite {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'sr', description = 'Продажа ранга (частные)', text = '{sellrank({id})}&/me достаёт документы на подпись и передаёт их человеку напротив&', arg = '{id}', enable = true, waiting = '2', bind = "{}", in_fastmenu = true },
					{cmd = 'rp', description = 'Квест РП', text = '/fractionrp {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'gr', description = 'Сменить ранг', text = '{show_rank_menu}&/todo Вот тебе новая форма!*протягивая форму человеку напротив &/giverank {id} {get_rank}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'fmutes', description = 'Выдать мут (10м)', text = '/fmutes {id} Подумай о своём поведении', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'funmute', description = 'Снять мут', text = '/funmute {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'vig', description = 'Дать выговор', text = '/f {get_ru_nick({id})}, ты провинился(-лась) в {arg}!&/fwarn {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'unvig', description = 'Снять выговор', text = '/f {get_ru_nick({id})}, ты прощён(-а)!&/unfwarn {id}', arg = '{id}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'unv', description = 'Уволить', text = '/r Аривидерчи, {get_ru_nick({id})}&/uninvite {id} {arg}', arg = '{id} {arg}', enable = true, waiting = '2', bind = "{}"},
					{cmd = 'point', description = 'Установить метку', text = '/f Фастом все ко мне!&/point', arg = '', enable = true, waiting = '2', bind = "{}"},
				}
			}
		}
	},
	piemenu = {
		name = 'Круговое меню',
		path = config_dir .. "/PieMenu.json",
		data = {}
	},
	buttons = {
		name = 'Кнопочки',
		path = config_dir .. "/Buttons.json",
		data = {
			{
				enable = false,
				name = 'Броник',
				icon = 'SHIELD',
				action = '/armour',
				size = {x = 100, y = 25},
				pos = {x = 100, y = 400}
			}
		}
	},
	notes = {
		name = 'Заметки',
		path = config_dir .. "/Notes.json",
		data = {}
	},
	weapon = {
		name = 'Оружие',
		path = config_dir .. "/Weapon.json",
		data = {
            list = {
                {id = 0, name = 'кулаки', enable = true, rpTake = 2},
				{id = 1, name = 'кастеты', enable = false, rpTake = 2},
				{id = 2, name = 'клюшку для гольфа', enable = false, rpTake = 1},
				{id = 3, name = 'дубинку', enable = true, rpTake = 3},
				{id = 4, name = 'острый нож', enable = false, rpTake = 3},
				{id = 5, name = 'биту', enable = false, rpTake = 1},
				{id = 6, name = 'лопату', enable = true, rpTake = 1},
				{id = 7, name = 'кий', enable = false, rpTake = 1},
				{id = 8, name = 'катану', enable = false, rpTake = 1},
				{id = 9, name = 'бензопилу', enable = false, rpTake = 1},
				{id = 10, name = 'игрушку', enable = false, rpTake = 2},
				{id = 11, name = 'большую игрушку', enable = false, rpTake = 2},
				{id = 12, name = 'моторную игрушку', enable = false, rpTake = 2},
				{id = 13, name = 'большую игрушку', enable = false, rpTake = 2},
				{id = 14, name = 'букет цветов', enable = true, rpTake = 1},
				{id = 15, name = 'трость', enable = false, rpTake = 1},
				{id = 16, name = 'осколочную гранату', enable = false, rpTake = 3},
				{id = 17, name = 'дымовую гранату', enable = true, rpTake = 3},
				{id = 18, name = 'коктейль Молотова', enable = true, rpTake = 3},
				{id = 22, name = 'пистолет Colt45', enable = false, rpTake = 4, range = 35},
				{id = 23, name = "пистолет с глушителем", enable = true, rpTake = 4, range = 35},
				{id = 24, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 25, name = 'дробовик', enable = true, rpTake = 1, range = 40},
				{id = 26, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 27, name = 'улучшенный обрез', enable = false, rpTake = 1, range = 40},
				{id = 28, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 29, name = 'ПП MP5', enable = true, rpTake = 4, range = 45},
				{id = 30, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 31, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 32, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 33, name = 'винтовку Rifle', enable = true, rpTake = 1, range = 100},
				{id = 34, name = 'снайперскую винтовку', enable = true, rpTake = 1, range = 100},
				{id = 35, name = 'РПГ', enable = false, rpTake = 1, range = 55},
				{id = 36, name = 'ПТУР', enable = false, rpTake = 1, range = 55},
				{id = 37, name = 'огнемёт', enable = false, rpTake = 1, range = 5.1},
				{id = 38, name = 'миниган', enable = false, rpTake = 1, range = 75},
				{id = 39, name = 'динамит', enable = false, rpTake = 3},
				{id = 40, name = 'детонатор', enable = false, rpTake = 3},
				{id = 41, name = 'перцовый баллончик', enable = true, rpTake = 2, range = 6.1},
				{id = 42, name = 'огнетушитель', enable = true, rpTake = 1, range = 10.1},
				{id = 43, name = 'фотоаппарат', enable = true, rpTake = 2},
				{id = 44, name = 'прибор ночного видения', enable = false, rpTake = 3},
				{id = 45, name = 'тепловизор', enable = false, rpTake = 3},
				{id = 46, name = 'парашют', enable = true, rpTake = 1},
				-- gta sa damage reason
				{id = 47, name = 'оружие', enable = false, rpTake = 1},
				{id = 48, name = 'броню', enable = false, rpTake = 1},
				{id = 49, name = 'удар транспортом', enable = false, rpTake = 1},
				{id = 50, name = 'удар транспортом', enable = false, rpTake = 1},
				{id = 51, name = 'взрывную волну', enable = false, rpTake = 1},
				{id = 52, name = 'стрельбу из транспорта', enable = false, rpTake = 1},
				{id = 53, name = 'утопление', enable = false, rpTake = 1},
				{id = 54, name = 'удар тюнингом', enable = false, rpTake = 1},
				{id = 56, name = 'ближний бой', enable = false, rpTake = 1},
				{id = 57, name = 'оружие', enable = false, rpTake = 1},
				{id = 58, name = 'сигнальную ракету', enable = false, rpTake = 1},
				{id = 59, name = 'танковый снаряд', enable = false, rpTake = 1},
				-- CUSTOM GUN
				{id = 60, name = 'джетпак', enable = true, rpTake = 1},
				{id = 61, name = 'бинокль', enable = true, rpTake = 1},
				{id = 70, name = 'джетпак', enable = true, rpTake = 1}
            },
			list_arizona = {
				{id = 71, name = 'пистолет Desert Eagle Steel', enable = true, rpTake = 4, range = 35},
				{id = 72, name = 'пистолет Desert Eagle Gold', enable = true, rpTake = 4, range = 35},
				{id = 73, name = 'пистолет Glock Gradient', enable = true, rpTake = 4, range = 35},
				{id = 74, name = 'пистолет Desert Eagle Flame', enable = true, rpTake = 4, range = 35},
				{id = 75, name = 'пистолет Python Royal', enable = true, rpTake = 4, range = 50},
				{id = 76, name = 'пистолет Python Silver', enable = true, rpTake = 4, range = 50},
				{id = 77, name = 'автомат AK-47 Roses', enable = true, rpTake = 1, range = 60},
				{id = 78, name = 'автомат AK-47 Gold', enable = true, rpTake = 1, range = 60},
				{id = 79, name = 'пулемёт M249 Graffiti', enable = true, rpTake = 1, range = 90},
				{id = 80, name = 'золотую Сайгу', enable = true, rpTake = 1, range = 40},
				{id = 81, name = 'ПП Standart', enable = true, rpTake = 4, range = 45},
				{id = 82, name = 'пулемёт M249', enable = true, rpTake = 1, range = 90},
				{id = 83, name = 'ПП Skorp', enable = true, rpTake = 4, range = 35},
				{id = 84, name = 'автомат AKS74 камуфляжный', enable = true, rpTake = 1, range = 65},
				{id = 85, name = 'автомат AK47 камуфляжный', enable = true, rpTake = 1, range = 65},
				{id = 86, name = 'дробовик Rebecca', enable = true, rpTake = 1, range = 40},
				{id = 87, name = 'Doomgun', enable = true, rpTake = 1, range = 35},
				{id = 88, name = 'ледяной меч', enable = true, rpTake = 1},
				{id = 89, name = 'портальную пушку', enable = true, rpTake = 4, range = 35},
				{id = 90, name = 'оглушающую гранату', enable = true, rpTake = 3},
				{id = 91, name = 'ослепляющую гранату', enable = true, rpTake = 3},
				{id = 92, name = 'снайперскую винтовку TAC50', enable = true, rpTake = 1, range = 100},
				{id = 93, name = 'оглушающий пистолет', enable = true, rpTake = 4, range = 12},
				{id = 94, name = 'снежную пушку', enable = true, rpTake = 1, range = 35},
				{id = 95, name = 'пиксельный бластер', enable = true, rpTake = 3, range = 35},
				{id = 96, name = 'автомат M4 Gold', enable = true, rpTake = 1, range = 90},
				{id = 97, name = 'бандитский дробовик', enable = true, rpTake = 1, range = 40},
				{id = 98, name = 'ПП Uzi Graffiti', enable = true, rpTake = 4, range = 35},
				{id = 99, name = 'золотую монтировку', enable = true, rpTake = 1},
				{id = 100, name = 'биту Compton', enable = true, rpTake = 1},
				{id = 101, name = 'пистолет SciFi Deagle', enable = true, rpTake = 4, range = 35},
				{id = 102, name = 'автомат SciFi AK47', enable = true, rpTake = 1, range = 65},
				{id = 103, name = 'дробовик SciFi', enable = true, rpTake = 1, range = 40},
				{id = 104, name = 'нож SciFi', enable = true, rpTake = 3},
				{id = 105, name = 'сканер', enable = false, rpTake = 4},
				{id = 106, name = 'золотой нож', enable = true, rpTake = 3},
				{id = 107, name = 'катану Нир', enable = true, rpTake = 1},
				{id = 108, name = 'холодное оружие', enable = true, rpTake = 3},
				{id = 109, name = "электрошокер Taser X26P", enable = true, rpTake = 4, range = 12},
				{id = 110, name = 'огненную кирку', enable = true, rpTake = 1},
				{id = 111, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 112, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 113, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 114, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 115, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 116, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 117, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 118, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 119, name = 'обрез Ржавый Огонь', enable = true, rpTake = 4, range = 35},
				{id = 120, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 121, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 122, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 123, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 124, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 125, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 126, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 127, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 128, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 129, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 130, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 131, name = 'автомат M4 Лесная Засада', enable = true, rpTake = 1, range = 90},
				{id = 132, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 133, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 134, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 135, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 136, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 137, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 138, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 139, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 140, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 141, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 142, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 143, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 144, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 145, name = 'снайперскую винтовку', enable = true, rpTake = 1, range = 100},
				{id = 146, name = 'снайперскую винтовку', enable = true, rpTake = 1, range = 100},
				{id = 147, name = 'снайперскую винтовку', enable = true, rpTake = 1, range = 100},
				{id = 148, name = 'снайперскую винтовку', enable = true, rpTake = 1, range = 100},
				{id = 149, name = 'дробовик', enable = true, rpTake = 1, range = 40},
				{id = 150, name = 'дробовик', enable = true, rpTake = 1, range = 40},
				{id = 151, name = 'дробовик', enable = true, rpTake = 1, range = 40},
				{id = 152, name = 'дробовик', enable = true, rpTake = 1, range = 40},
				{id = 153, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 154, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 155, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 156, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 157, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 158, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				-- ARZ CUSTOM GUN: obj98
				{id = 159, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 160, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 161, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 162, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 163, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 164, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 165, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 166, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 167, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 168, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 169, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 170, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 171, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 172, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 173, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 174, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 175, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 176, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 177, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 178, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 179, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 180, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 181, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 182, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 183, name = 'автомат AK47', enable = true, rpTake = 1, range = 65},
				{id = 184, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 185, name = 'автомат M4', enable = true, rpTake = 1, range = 90},
				{id = 186, name = 'ПП Micro Uzi', enable = true, rpTake = 3, range = 35},
				{id = 187, name = 'ПП Tec9', enable = true, rpTake = 4, range = 35},
				{id = 188, name = 'обрез', enable = true, rpTake = 4, range = 35},
				{id = 189, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 190, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 191, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35}
			},
			list_rodina = {
				{id = 71, name = 'биту', enable = true, rpTake = 1},
				{id = 72, name = 'автомат M4 Gold', enable = true, rpTake = 1, range = 90},
				{id = 73, name = 'бандитский дробовик', enable = true, rpTake = 1, range = 40},
				{id = 74, name = 'ПП Uzi Graffiti', enable = true, rpTake = 4, range = 35},
				{id = 75, name = 'золотую монтировку', enable = true, rpTake = 1},
				{id = 76, name = 'биту Compton', enable = true, rpTake = 1},
				{id = 77, name = 'пистолет Glock Standard', enable = true, rpTake = 4, range = 35},
				{id = 78, name = 'пистолет Glock Gradient', enable = true, rpTake = 4, range = 35},
				{id = 79, name = 'пистолет Glock Pink', enable = true, rpTake = 4, range = 35},
				{id = 80, name = 'пистолет Desert Eagle Red', enable = true, rpTake = 4, range = 35},
				{id = 81, name = 'пистолет Desert Eagle Black', enable = true, rpTake = 4, range = 35},
				{id = 82, name = 'пистолет Desert Eagle Flame', enable = true, rpTake = 4, range = 35},
				{id = 83, name = 'пистолет Desert Eagle Classic', enable = true, rpTake = 4, range = 35},
				{id = 84, name = 'автомат AK47 Standard', enable = true, rpTake = 1, range = 65},
				{id = 85, name = 'автомат AK-47 Roses', enable = true, rpTake = 1, range = 60},
				{id = 86, name = 'автомат AK-47 Gold', enable = true, rpTake = 1, range = 60},
				{id = 87, name = 'пистолет Python Eagle', enable = true, rpTake = 4, range = 50},
				{id = 88, name = 'пистолет Python Standard', enable = true, rpTake = 4, range = 50},
				{id = 89, name = 'пистолет Python Royal', enable = true, rpTake = 4, range = 50},
				{id = 90, name = 'пистолет Python Silver', enable = true, rpTake = 4, range = 50},
				{id = 91, name = 'автомат AKS74 Black', enable = true, rpTake = 1, range = 65},
				{id = 92, name = 'автомат AKS74 Standard', enable = true, rpTake = 1, range = 65},
				{id = 93, name = 'автомат AKS74 Gloss', enable = true, rpTake = 1, range = 65},
				{id = 94, name = 'пистолет Макарова Black', enable = true, rpTake = 4, range = 35},
				{id = 95, name = 'пистолет Макарова Standard', enable = true, rpTake = 4, range = 35},
				{id = 96, name = 'пистолет Макарова Romanov', enable = true, rpTake = 4, range = 35},
				{id = 97, name = 'пистолет Макарова Gold', enable = true, rpTake = 4, range = 35},
				{id = 98, name = 'пистолет ТТ Standard', enable = true, rpTake = 4, range = 35},
				{id = 99, name = 'пистолет ТТ Brown', enable = true, rpTake = 4, range = 35},
				{id = 100, name = 'пистолет ТТ СССР 1', enable = true, rpTake = 4, range = 35},
				{id = 101, name = 'пистолет ТТ СССР 2', enable = true, rpTake = 4, range = 35},
				{id = 102, name = 'ПП Skorp Black', enable = true, rpTake = 4, range = 35},
				{id = 103, name = 'ПП Skorp Gold', enable = true, rpTake = 4, range = 35},
				{id = 104, name = 'ПП Skorp Standard', enable = true, rpTake = 4, range = 35},
				{id = 105, name = 'пулемёт M249 Deserted', enable = true, rpTake = 1, range = 90},
				{id = 106, name = 'пулемёт M249 Vietnam', enable = true, rpTake = 1, range = 90},
				{id = 107, name = 'пулемёт M249', enable = true, rpTake = 1, range = 90},
				{id = 108, name = 'пулемёт M249 Graffiti', enable = true, rpTake = 1, range = 90},
				{id = 109, name = 'портальную пушку', enable = true, rpTake = 4, range = 35},
				{id = 110, name = 'пиксельный бластер', enable = true, rpTake = 3, range = 35},
				{id = 111, name = 'биту', enable = true, rpTake = 1},
				{id = 112, name = 'ПП Standart', enable = true, rpTake = 4, range = 45},
				{id = 113, name = 'золотую Сайгу', enable = true, rpTake = 1, range = 40},
				{id = 114, name = 'Сайгу Black', enable = true, rpTake = 1, range = 40},
				{id = 115, name = 'Сайгу Light', enable = true, rpTake = 1, range = 40},
				{id = 116, name = 'винтовку Мосина', enable = true, rpTake = 1, range = 100},
				{id = 117, name = 'винтовку Remington Royal', enable = true, rpTake = 1, range = 100},
				{id = 118, name = 'автомат AK47 камуфляжный', enable = true, rpTake = 1, range = 65},
				{id = 119, name = 'автомат AK47 Camouflage', enable = true, rpTake = 1, range = 65},
				{id = 120, name = 'автомат AKS74 камуфляжный', enable = true, rpTake = 1, range = 65},
				{id = 121, name = 'автомат AKS74 Camouflage', enable = true, rpTake = 1, range = 65},
				{id = 122, name = 'пистолет Desert Eagle Camouflage', enable = true, rpTake = 4, range = 35},
				{id = 123, name = 'пистолет Desert Eagle Camouflage', enable = true, rpTake = 4, range = 35},
				{id = 124, name = 'пистолет Glock Camouflage', enable = true, rpTake = 4, range = 35},
				{id = 125, name = 'пистолет Glock Camouflage', enable = true, rpTake = 4, range = 35},
				{id = 126, name = 'Сайгу Camouflage', enable = true, rpTake = 1, range = 40},
				{id = 127, name = 'Сайгу Camouflage', enable = true, rpTake = 1, range = 40},
				{id = 128, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 129, name = 'пистолет Desert Eagle', enable = true, rpTake = 4, range = 35},
				{id = 130, name = 'огненную катану', enable = true, rpTake = 1},
				{id = 131, name = 'меч CP', enable = true, rpTake = 1},
				{id = 132, name = 'дробовик Rebecca', enable = true, rpTake = 1, range = 40},
				{id = 133, name = 'молот Queen', enable = true, rpTake = 1},
				{id = 134, name = 'меч Лича', enable = true, rpTake = 1},
				{id = 135, name = 'меч Ведьмака', enable = true, rpTake = 1},
				{id = 136, name = 'ПП Skorp Standard', enable = true, rpTake = 4, range = 35}
			},
            rpTakeNames = {
				{"из-за спины", "за спину"},
				{"из кармана", "в карман"},
				{"из пояса", "на пояс"},
				{"из кобуры", "в кобуру"}
			},
            gunActions = {
                on = {},
                off = {},
                partOn = {},
                partOff = {}
            },
			byId = {},
            oldGun = nil,
            nowGun = 0
        }
	},
	camhack = {
		name = 'Свободная камера',
		path = config_dir .. "/CamHack.json",
		data = {
			general = {hud = true, chat_bubble = false},
			binds = {
				activate = '[18, 67]', disable = '[18, 86]',
				foward = '[87]', back = '[83]', left = '[65]', right = '[68]',
				left_foward = '[81]', right_foward = '[69]', up = '[16]', down = '[17]',
				speed_plus = '[187]', speed_minus = '[189]', hud = '[121]'
			}
		}
	},
	time_weather = {
		name = 'Время и погода',
		path = config_dir .. "/TimeWeather.json",
		data = {
			my_time = 12,
			my_weather = 1,
			block_time = false,
			block_weather = false
		}
	},
	vehicles = {
		name = 'Транспорт',
		path = config_dir .. "/Vehicles.json",
		data = {},
		byId = {},
		cache = {}
	},
	crosshair = {
		name = 'Цветной прицел',
		path = config_dir .. "/Crosshair.json",
		data = { -- colors in r, g, b
			standart_color = {0, 255, 255},
			enemy_color = {255, 0, 0},
			check_weapon_range = true,
			show_weapon_range = true,
			is_legendary_stripe = false,
		}
	},
    smart_uk = {
		name = 'Умный Розыск',
		path = config_dir .. "/SmartUK.json",
		data = {}
	},
    smart_pdd = {
		name = 'Умные Штрафы',
		path = config_dir .. "/SmartPDD.json",
		data = {}
	},
    smart_rptp = {
		name = 'Умный Срок',
		path = config_dir .. "/SmartRPTP.json",
		data = {}
	},
	ads_history = {
		name = 'История Объявлений',
		path = config_dir .. "/ADS.json",
		data = {}
	}
}
function save_module(key)
	local module = modules[key]
	if not module then print('Неизвестный модуль: ' .. tostring(key)) return false end
	module.gui_list_cache = nil
	local saved, err = write_json_file(module.path, module.data)
	if not saved then
		print('Не удалось сохранить модуль "' .. module.name .. '": ' .. tostring(err))
		return false
	end
	print('Модуль "' .. module.name .. '" сохранен')
	return true
end
function load_module(key)
	local module = modules[key]
	if not module then print('Неизвестный модуль: ' .. tostring(key)) return false end
	if not doesFileExist(module.path) then
		print('Модуль "' .. module.name .. '" инициализирован')
		return save_module(key)
	end
	local file, open_error = io.open(module.path, 'r')
	if not file then
		print('Не удалось открыть модуль "' .. module.name .. '": ' .. tostring(open_error or 'unknown error'))
		return false
	end
	local read_ok, contents = pcall(file.read, file, '*a')
	file:close()
	if not read_ok or type(contents) ~= 'string' or contents == '' then
		print('Модуль "' .. module.name .. '" пуст или не читается; восстановлены значения по умолчанию')
		local preserved, preserve_error = preserve_invalid_file(module.path)
		if not preserved then print('Не удалось сохранить поврежденный модуль: ' .. tostring(preserve_error)) return false end
		return save_module(key)
	end
	local decode_ok, loaded = pcall(decodeJson, contents)
	if not decode_ok or type(loaded) ~= 'table' then
		print('Модуль "' .. module.name .. '" содержит поврежденный JSON; восстановлены значения по умолчанию')
		local preserved, preserve_error = preserve_invalid_file(module.path)
		if not preserved then print('Не удалось сохранить поврежденный модуль: ' .. tostring(preserve_error)) return false end
		return save_module(key)
	end
	local changed = merge_defaults(module.data, loaded)
	if key == 'commands' then
		loaded.fraction.police_or_prison = module.data.fraction.police_or_prison
		loaded.fraction.police = module.data.fraction.police
		loaded.fraction.prison = module.data.fraction.prison
		loaded.fraction.hospital = module.data.fraction.hospital
		loaded.fraction.mafia = module.data.fraction.mafia
	end
	module.data = loaded
	if changed then
		if not save_module(key) then return false end
		print('Модуль "' .. module.name .. '" дополнен новыми параметрами')
	else
		print('Модуль "' .. module.name .. '" загружен')
	end
	return true
end
function load_modules()
	load_module('player')
	load_module('commands')
	load_module('notes')
	load_module('weapon')
	load_module('time_weather')
	load_module('camhack')
	if doesFileExist(modules.vehicles.path) then load_module('vehicles') end
	if not (isMode('mafia') or isMode('ghetto')) then load_module('departament') end
	if IS_MOBILE then load_module('buttons') end
	if pie_ok then load_module('piemenu') else settings.general.piemenu = false save_settings() end
	if memory_ok and jit.arch ~= 'arm64' then load_module('crosshair') else settings.general.crosshair = false save_settings() end
	if isMode('police') or isMode('fbi') then load_module('smart_uk') load_module('smart_pdd') end
	if isMode('prison') then load_module('smart_rptp') end
	if isMode('smi') then load_module('ads_history') end
end
load_modules()
------------------------------------------ GUI & MODULES -------------------------------------------
local ASSAINT = {}
local MODULE = {
	Initial = {
		Window = imgui.new.bool(),
		input = imgui.new.char[256](),
		slider = imgui.new.int(0),
		step = 0,
		fraction_type_selector = 0,
		fraction_type_selector_text = 'Без организации',
		fraction_type_icon = nil,
		step2_result = 0,
		fraction_selector = 0,
		fraction_selector_text = '',
	},
	Main = {
		Window = imgui.new.bool(),
		theme = imgui.new.int(tonumber(settings.ui.theme)),
		input = imgui.new.char[256](),
		checkbox = {
			analytics = imgui.new.bool(settings.general.analytics),
			mobile_stop_button = imgui.new.bool(settings.general.mobile_stop_button or false),
			mobile_fastmenu_button = imgui.new.bool(settings.general.mobile_fastmenu_button or false),
			mobile_piemenu_button = imgui.new.bool(settings.general.piemenu or false),
		},
		selector = {

		},
		slider = {
			transparent = imgui.new.int(tonumber(settings.ui.transparent)),
			rank = imgui.new.int(),
			dpi = imgui.new.float(tonumber(settings.ui.dpi)),
		},
		mmcolor = imgui.new.float[3](),
		msgcolor = imgui.new.float[3](),
	},
	Binder = {
		Window = imgui.new.bool(),
		waiting_slider = imgui.new.float(0),
		ComboTags = imgui.new.int(),
		input_cmd = imgui.new.char[256](),
		input_description = imgui.new.char[256](),
		input_text = imgui.new.char[8192](),
		item_list = {
			u8('Без аргументов'),
			u8('Любое значение'),
			u8('ID игрока'),
			u8('ID игрока и любое значение (пример /vig 429 Без бейджика)'),
			u8('ID игрока и любое число и любое значение  (пример /su 429 2 Неподчинение)')
		},
		ImItems = nil,
		data = {
			change_waiting = nil,
			change_cmd = nil,
			change_text = nil,
			change_arg = nil,
			change_bind = nil,
			command_list = nil,
			input_description = nil
		},
		state = {
			isActive = false,
			isStop = false,
			isPause = false
		},
		input_search_tag = imgui.new.char[64](),
		tag = {},
		tags = {},
		tags_cache = {updated_at = -math.huge, examples = {}},
	},
	CommandNames = {
		st = true, bt = true, sw = true, bw = true, helper = true, binder = true, hm = true,
		cam = true, fov = true, stop = true, fixsize = true, pnv = true, irv = true, cruise = true,
		tab = true, activate = true, debug = true, mb = true, dep = true, sob = true, sum = true,
		tsm = true, afind = true, wanted = true, wanteds = true, patrool = true, post = true, pum = true,
		zeks = true, lm = true, fcleaner = true, frp = true, premium = true, finka = true,
	},
	Note = {
		Window = imgui.new.bool(),
		input_text = imgui.new.char[1048576](),
		input_name = imgui.new.char[256](),
		show_note_name = '',
		show_note_text = '',
	},
	Buttons = {
		Windows = {},
		Editor = {
			icon = '',
			name = imgui.new.char[256](),
			action = imgui.new.char[256](),
			size = {x = imgui.new.int(75), y = imgui.new.int(25)}
		}
	},
	Members = {
		Window = imgui.new.bool(),
		all = {},
		new = {},
		upd = {},
		info = {fraction = '', check = false, open_pending = false},
	},
	Premium = {
		Window = imgui.new.bool(),
		amount = imgui.new.char[12]('100000'),
		min_amount = 100000,
		max_amount = 20000000,
		selected = {},
		counts = {},
		sending = false
	},
	Finkovoz = {
		Window = imgui.new.bool(),
		summary = u8'Доступно 0 бизнесов на общую сумму $0',
		max_input = imgui.new.int(),
		cargo = 0,
		max_cargo = default_settings.mafia.finkovozka.max,
		scan_timeout = 5,
		refresh_interval = 0.1,
		catalog_path = config_dir .. '/Business.json',
		format_amount = function(amount)
			local grouped = ('%.0f'):format(amount):reverse():gsub('(%d%d%d)', '%1.'):reverse()
			return (grouped:gsub('^%.', ''))
		end,
		distance = function(a, b)
			return getDistanceBetweenCoords3d(a.x, a.y, a.z, b.x, b.y, b.z)
		end,
	},
	RPWeapon = {
		Window = imgui.new.bool(),
		ComboTags = imgui.new.int(),
		item_list = {u8'Спина', u8'Карман', u8'Пояс', u8'Кобура'},
		ImItems = imgui.new['const char*'][4]({u8'Спина', u8'Карман', u8'Пояс', u8'Кобура'}),
		input_search = imgui.new.char[256]('')
	},
	CruiseControl = {
		active = false,
		wait_point = false,
		vehicle = nil,
		point = {x = 0, y = 0, z = 0}
	},
	-- goss
	Departament = {
		Window = imgui.new.bool(),
		text = imgui.new.char[256](),
		fm = imgui.new.char[32](u8(modules.departament.data.dep_fm)),
		tag1 = imgui.new.char[32](u8(modules.departament.data.dep_tag1)),
		tag2 = imgui.new.char[32](u8(modules.departament.data.dep_tag2)),
		new_tag = imgui.new.char[32](),
		checkbox = {anti_skobki = imgui.new.bool(modules.departament.data.anti_skobki or false)},
		selector = {tag = imgui.new.int(0), fm = imgui.new.int(0)}
	},
	Post = {
		Window = imgui.new.bool(),
		input = imgui.new.char[256](),
		ComboCode = imgui.new.int(5),
		codes = {'CODE 0', 'CODE 1', 'CODE 2', 'CODE 2 HIGH', 'CODE 3', 'CODE 4', 'CODE 4 ADAM', 'CODE 5', 'CODE 6', 'CODE 7', 'CODE 30', 'CODE 30 RINGER', 'CODE 37', 'CODE TOM'},
		ImItemsCode = nil,
		name = '',
		code = 'CODE 4',
		active = false,
		start_time = 0,
		current_time = 0,
		time = 0,
		last_doklad_interval = 0,
	},
	-- mj
	Wanted = {
		Window = imgui.new.bool(),
		updwanteds = {},
		is_update_process = false,
		is_find_process = false,
		open_pending = false,
		all = {},
		new = {},
		checker = false,
	},
	Patrool = {
		Window = imgui.new.bool(),
		ComboMark = imgui.new.int(0),
		marks = {'ADAM', 'LINCOLN', 'MARY', 'KING', 'HENRY', 'AIR', 'ASD', 'CHARLIE', 'ROBERT', 'SUPERVISOR', 'DAVID', 'EDWARD', 'NORA'},
		ImItemsMark = nil,
		ComboCode = imgui.new.int(5),
		codes = {'CODE 0', 'CODE 1', 'CODE 2', 'CODE 2 HIGH', 'CODE 3', 'CODE 4', 'CODE 4 ADAM', 'CODE 5', 'CODE 6', 'CODE 7', 'CODE 30', 'CODE 30 RINGER', 'CODE 37', 'CODE TOM'},
		ImItemsCode = nil,
		active = false,
		start_time = 0,
		current_time = 0,
		time = 0,
		last_doklad_interval = 0,
		code = 'CODE 4',
	},
	SumMenu = {
		Window = imgui.new.bool(),
		input = imgui.new.char[256](),
		form_su = '',
		player_id = nil
	},
	TsmMenu = {
		Window = imgui.new.bool(),
		input = imgui.new.char[256](),
		player_id = nil
	},
	-- prison
	ArmyPatrool = {
		post = ''
	},
	PumMenu = {
		Window = imgui.new.bool(),
		input = imgui.new.char[256](),
		player_id = nil
	},
	-- hospital
	MedCard = {
		Window = imgui.new.bool(),
		days = imgui.new.int(3),
		status = imgui.new.int(3),
		player_id = nil
	},
	Recept = {
		Window = imgui.new.bool(),
		recepts = imgui.new.int(1),
		player_id = nil
	},
	Antibiotik = {
		Window = imgui.new.bool(),
		ants = imgui.new.int(1),
		player_id = nil
	},
	HealChat = {
		Window = imgui.new.bool(),
		bool = false,
		player_id = nil,
		worlds = {'вылечи', 'лечи', 'хил', 'лек', 'heal', 'hil', 'lek', 'табл', 'болит', 'голова', 'лекни', 'ktr', 'ktxb', 'ujkjdf'},
	},
	GoDeath = {
		player_id = nil,
		locate = '',
		city = ''
	},
	MedicalPrice = {
		heal         = imgui.new.char[12](u8(settings.mh.price.heal)),
		heal_vc      = imgui.new.char[12](u8(settings.mh.price.heal_vc)),
		healactor    = imgui.new.char[12](u8(settings.mh.price.healactor)),
		healactor_vc = imgui.new.char[12](u8(settings.mh.price.healactor_vc)),
		medosm       = imgui.new.char[12](u8(settings.mh.price.medosm)),
		mticket      = imgui.new.char[12](u8(settings.mh.price.mticket)),
		healbad      = imgui.new.char[12](u8(settings.mh.price.healbad)),
		recept       = imgui.new.char[12](u8(settings.mh.price.recept)),
		ant          = imgui.new.char[12](u8(settings.mh.price.ant)),
		med7         = imgui.new.char[12](u8(settings.mh.price.med7)),
		med14        = imgui.new.char[12](u8(settings.mh.price.med14)),
		med30        = imgui.new.char[12](u8(settings.mh.price.med30)),
		med60        = imgui.new.char[12](u8(settings.mh.price.med60)),
	},
	-- SMI
	SmiEdit = {
		Window = imgui.new.bool(),
		input_edit_text = imgui.new.char[512](),
		input_search = imgui.new.char[256](),
		ad_message = '',
		ad_from = '',
		ad_from_id = -1,
		ad_dialog_id = '',
		adshistory_orig = '',
		adshistory_input_text = imgui.new.char[256](),
		skip_dialogd = false,
		ad_repeat_count = 0,
		last_ad_text = "",
		vip_pause = false,
		is_active_ad = false,
		is_active_auto_ad = false,
	},
	-- AS
	LicensePrice = {
		avto1 = imgui.new.char[12](u8(settings.lc.price.avto1)),
		avto2 = imgui.new.char[12](u8(settings.lc.price.avto2)),
		avto3 = imgui.new.char[12](u8(settings.lc.price.avto3)),
		moto1 = imgui.new.char[12](u8(settings.lc.price.moto1)),
		moto2 = imgui.new.char[12](u8(settings.lc.price.moto2)),
		moto3 = imgui.new.char[12](u8(settings.lc.price.moto3)),
		fish1 = imgui.new.char[12](u8(settings.lc.price.fish1)),
		fish2 = imgui.new.char[12](u8(settings.lc.price.fish2)),
		fish3 = imgui.new.char[12](u8(settings.lc.price.fish3)),
		swim1 = imgui.new.char[12](u8(settings.lc.price.swim1)),
		swim2 = imgui.new.char[12](u8(settings.lc.price.swim2)),
		swim3 = imgui.new.char[12](u8(settings.lc.price.swim3)),
		gun1 = imgui.new.char[12](u8(settings.lc.price.gun1)),
		gun2 = imgui.new.char[12](u8(settings.lc.price.gun2)),
		gun3 = imgui.new.char[12](u8(settings.lc.price.gun3)),
		hunt1 = imgui.new.char[12](u8(settings.lc.price.hunt1)),
		hunt2 = imgui.new.char[12](u8(settings.lc.price.hunt2)),
		hunt3 = imgui.new.char[12](u8(settings.lc.price.hunt3)),
		klad1 = imgui.new.char[12](u8(settings.lc.price.klad1)),
		klad2 = imgui.new.char[12](u8(settings.lc.price.klad2)),
		klad3 = imgui.new.char[12](u8(settings.lc.price.klad3)),
		taxi1 = imgui.new.char[12](u8(settings.lc.price.taxi1)),
		taxi2 = imgui.new.char[12](u8(settings.lc.price.taxi2)),
		taxi3 = imgui.new.char[12](u8(settings.lc.price.taxi3)),
		mexa1 = imgui.new.char[12](u8(settings.lc.price.mexa1)),
		mexa2 = imgui.new.char[12](u8(settings.lc.price.mexa2)),
		mexa3 = imgui.new.char[12](u8(settings.lc.price.mexa3)),
		fly1 = imgui.new.char[12](u8(settings.lc.price.fly1)),
		fly2 = imgui.new.char[12](u8(settings.lc.price.fly2)),
		fly3 = imgui.new.char[12](u8(settings.lc.price.fly3)),
		train1 = imgui.new.char[12](u8(settings.lc.price.train1)) -- rodina
	},
	-- FD
	Fires = {
		isZone = false,
		isDialog = false,
		dialogId = -1,
		location = '',
		locations = '',
		lvl = '-1',
	},
	-- INS
	Ins = {
		catch_ticket = {enable = false, nickname = nil},
	},
	-- GOV
	Zeks = {
		Window = imgui.new.bool(),
		updzeks = {},
		open_pending = false,
		all = {},
		new = {},
		checker = false,
	},
	-- 9/10
	GiveRank = {
		Window = imgui.new.bool(),
		number = imgui.new.int(5),
		player_id = nil
	},
	Sobes = {
		Window = imgui.new.bool(),
		player_id = nil
	},
	LeadTools = {
		vc_vize = {bool = false, player_id = nil},
		auto_uninvite = {checker = false, msg1 = '', msg2 = '', msg3 = '', player_id = nil, pending_player_id = nil},
		spawncar = false,
		platoon = {check = false, player_id = nil},
		cleaner = {day_afk = 0, reason_day = 0, uninvite = false, awaiting_page = false, awaiting_confirmation = false, confirmation_timed_out = false, players_to_kick = {}},
		sell_rank = {checker = false, player_id = nil},
	},
	-- others
	FreeLimitWindow = false,
	CamHack = {
		ControlWindow = imgui.new.bool(),
		active = false,
		speed = 0.2,
		hotkeys = {},
		keys = {},
		bind_specs = {
			{key = 'activate', label = 'Включить камеру'},
			{key = 'disable', label = 'Выключить камеру'},
			{key = 'foward', label = 'Вперёд'}, {key = 'back', label = 'Назад'},
			{key = 'left', label = 'Влево'}, {key = 'right', label = 'Вправо'},
			{key = 'left_foward', label = 'Влево и вперёд'}, {key = 'right_foward', label = 'Вправо и вперёд'},
			{key = 'up', label = 'Подняться'}, {key = 'down', label = 'Опуститься'},
			{key = 'speed_plus', label = 'Увеличить скорость'}, {key = 'speed_minus', label = 'Уменьшить скорость'},
			{key = 'hud', label = 'Интерфейс игры и радар'}
		}
	},
	AutoFlip = {is_process = false},
	AutoDoor = {
		last_action = -1,
		key_down = false,
		doors = {[1495] = true, [3089] = true, [1561] = true, [1557] = true, [19857] = true, [19302] = true, [2634] = true, [19303] = true},
		gates = {[968] = true, [975] = true, [1374] = true, [19912] = true, [988] = true, [19313] = true, [980] = true}
	},
	TimeWeather = {
		time = -1,
		weather = -1,
	},
	FOV = {
		enabled = settings.general.fov ~= 0,
		active = false,
	},
	Update = {
		Window = imgui.new.bool(),
		is_need_update = false,
		version = "",
		url = "",
		info = "",
		download_file = ""
	},
	CommandStop = {
		Window = imgui.new.bool()
	},
	CommandPause = {
		Window = imgui.new.bool()
	},
	LeaderFastMenu = {
		Window = imgui.new.bool(),
		player_id = nil
	},
	FastMenu = {
		Window = imgui.new.bool(),
		player_id = nil
	},
	PieMenu = {
		Window = imgui.new.bool(),
		editor = {
			icon = imgui.new.char[32](),
			name = imgui.new.char[32](),
			action = imgui.new.char[256](),
			selector = imgui.new.int(0),
			current = nil,
			history = {},
			title = '',
			item = nil
		}
	},
	FastMenuButton = {
		Window = imgui.new.bool()
	},
	FastMenuPlayers = {
		Window = imgui.new.bool()
	},
	Icons = {
		keys = {},
		input = imgui.new.char[32]()
	},
	Crosshair = {
		Window = imgui.new.bool(),
		InfoWindow = imgui.new.bool(),
		check_weapon_range = imgui.new.bool(modules.crosshair.data.check_weapon_range),
		show_weapon_range = imgui.new.bool(modules.crosshair.data.show_weapon_range),
		show_weapon_range_color = nil,
		is_legendary_stripe = imgui.new.bool(modules.crosshair.data.is_legendary_stripe),
		standart_color = imgui.new.float[3](modules.crosshair.data.standart_color[1] / 255, modules.crosshair.data.standart_color[2] / 255, modules.crosshair.data.standart_color[3] / 255),
		enemy_color = imgui.new.float[3](modules.crosshair.data.enemy_color[1] / 255, modules.crosshair.data.enemy_color[2] / 255, modules.crosshair.data.enemy_color[3] / 255),
		last_sight_color = nil,
		distance = nil,
		currentWeaponRange = nil,
	},
	Scoreboard = {
		Window = imgui.new.bool(),
		inputField = imgui.new.char[256](),
		call_checker = false,
		queue = 0,
		queue_loading = false,
		queue_last_request = 0,
		queue_server = 0,
		players_cache = {ids = {}, updated_at = 0}
	},
	VIP_USERS = {},
	mtgAccounts = {Mtg_Mods = {[8] = true}, Bogdan_Martelli = {[20] = true, [32] = true}},
	InfraredVision = false,
	NightVision = false,
	INPUT = {binder = {}, smi = {}},
	FONT = nil,
	DEBUG = false,
	MOBILE_PLAYER_ID = -1
}
MODULE.Patrool.ImItemsMark = imgui.new['const char*'][#MODULE.Patrool.marks](MODULE.Patrool.marks)
MODULE.Patrool.ImItemsCode = imgui.new['const char*'][#MODULE.Patrool.codes](MODULE.Patrool.codes)
MODULE.Post.ImItemsCode = imgui.new['const char*'][#MODULE.Post.codes](MODULE.Post.codes)
MODULE.Binder.ImItems = imgui.new['const char*'][#MODULE.Binder.item_list](MODULE.Binder.item_list)
MODULE.Binder.tags = {
	-- Игрок
    {
        key = "my_id",
        description = "Ваш ID",
        category = "Игрок",
		mode = 'all',
        func = function()
			if IS_MOBILE then return MODULE.MOBILE_PLAYER_ID else return select(2, sampGetPlayerIdByCharHandle(PLAYER_PED)) end
        end
    },
	{
		key = "my_ru_nick",
		description = "Ваше Имя Фамилия",
		category = "Игрок",
		mode = "all",
		func = function() return modules.player.data.name_surname end
	},
    {
        key = "my_nick",
        description = "Ваш никнейм",
        category = "Игрок",
		mode = 'all',
        func = function()
            return modules.player.data.nick
        end
    },
	{
		key = "my_rp_nick",
		description = "Ваш никнейм без _",
		category = "Игрок",
		mode = "all",
		func = function()
			return modules.player.data.nick:gsub('_',' ')
		end
	},
	{
		key = "my_doklad_nick",
		description = "Ваше И.Фамилия по форме",
		category = "Игрок",
		mode = "all",
		func = function()
			local nick = modules.player.data.nick
			local name, surname = nick:match('^(.+)%_(.+)$')
			if name and surname then return name:sub(1,1).."."..surname end
			return nick
		end
	},
	{
		key = "sex",
		description = "Символ 'а' если женский пол",
		category = "Игрок",
		mode = "all",
		func = function()
			return (modules.player.data.sex == 'Женщина') and 'а' or ''
		end
	},
	-- Фракция
	{
		key = "fraction",
		description = "Название вашей фракции",
		category = "Фракция",
		mode = "all",
		func = function() return modules.player.data.fraction end
	},
	{
		key = "fraction_rank",
		description = "Название вашего ранга",
		category = "Фракция",
		mode = "all",
		func = function() return modules.player.data.fraction_rank end
	},
	{
		key = "fraction_rank_number",
		description = "Номер вашего ранга",
		category = "Фракция",
		mode = "all",
		func = function() return modules.player.data.fraction_rank_number end
	},
	{
		key = "fraction_tag",
		description = "Тег вашей фракции",
		category = "Фракция",
		mode = "all",
		func = function() return modules.player.data.fraction_tag end
	},
	-- Общие
	{
		key = "get_nick({id})",
		description = "Никнейм игрока из ID",
		category = "Общее",
		mode = "all",
		func = function() return '' end
	},
	{
		key = "get_rp_nick({id})",
		description = "Никнейм игрока из ID без _",
		category = "Общее",
		mode = "all",
		func = function() return '' end
	},
	{
		key = "get_ru_nick({id})",
		description = "Имя Фамилия игрока из ID",
		category = "Общее",
		mode = "all",
		func = function() return '' end
	},
	{
		key = "get_time",
		description = "Текущее время",
		category = "Общее",
		mode = "all",
		func = function()
			if tonumber(getServerNumber()) > 300 then
				return os.date("%H:%M")
			else
				return os.date("%H:%M:%S")
			end
		end
	},
	{
		key = "get_date",
		description = "Текущая дата",
		category = "Общее",
		mode = "all",
		func = function()
			if tonumber(getServerNumber()) > 300 then
				return os.date("%d-%m-%Y")
			else
				return os.date("%d.%m.%Y")
			end
		end
	},
	{
		key = "get_rank",
		description = "Выбранный ранг",
		category = "Общее",
		mode = "all",
		func = function() return MODULE.GiveRank.number[0] end
	},
	{
		key = "get_square",
		description = "Текущий квадрат",
		category = "Общее",
		mode = "all",
		func = function()
			local KV = {[1]="А",[2]="Б",[3]="В",[4]="Г",[5]="Д",[6]="Ж",[7]="З",[8]="И",[9]="К",[10]="Л",[11]="М",[12]="Н",[13]="О",[14]="П",[15]="Р",[16]="С",[17]="Т",[18]="У",[19]="Ф",[20]="Х",[21]="Ц",[22]="Ч",[23]="Ш",[24]="Я"}
			local X,Y,Z = getCharCoordinates(playerPed)
			X = math.ceil((X+3000)/250)
			Y = math.ceil((Y*-1+3000)/250)
			Y = KV[Y]
			if Y then return (Y .. '-' .. X) else return X end
		end
	},
	{
		key = "get_area",
		description = "Текущий район",
		category = "Общее",
		mode = "all",
		func = function()
			local x,y,z = getCharCoordinates(PLAYER_PED)
			return get_area(x,y,z)
		end
	},
	{
		key = "get_city",
		description = "Текущий город",
		category = "Общее",
		mode = "all",
		func = function()
			local city = {[0]="Вне города",[1]="Лос Сантос",[2]="Сан Фиерро",[3]="Лас Вентурас"}
			return city[getCityPlayerIsIn(PLAYER_PED)]
		end
	},
	{
		key = "get_nearest_car",
		description = "Ближайшее т/с",
		category = "Общее",
		mode = "all",
		func = function() return get_near_car() end
	},
	{
		key = "get_drived_car",
		description = "Ближайшее т/с с водителем",
		category = "Общее",
		mode = "all",
		func = function() return get_near_car(true) end
	},
	-- ТРАНСПОРТ
	{
		key = "get_near_car_id",
		description = "ID ближайшего т/с",
		category = "Транспорт",
		mode = "all",
		func = function() return get_near_car(false, true) or '' end
	},
	{
		key = "get_car_units",
		description = "Напарники в вашем т/с",
		category = "Транспорт",
		mode = "all",
		func = function()
			if isCharInAnyCar(PLAYER_PED) then
				local car = storeCarCharIsInNoSave(PLAYER_PED)
				local success, passengers = getNumberOfPassengers(car)
				if IS_MOBILE and success and passengers == nil then passengers = success end
				if success and passengers and tonumber(passengers) > 0 then
					local my_passengers = {}
					for k, v in ipairs(getAllChars()) do
						local res, id = sampGetPlayerIdByCharHandle(v)
						if res and id ~= select(2, sampGetPlayerIdByCharHandle(PLAYER_PED)) then
							if isCharInAnyCar(v) then
								if car == storeCarCharIsInNoSave(v) then table.insert(my_passengers, id) end
							end
						end
					end
					if #my_passengers ~= 0 then
						local units = ''
						for _, idd in ipairs(my_passengers) do
							local nickname = sampGetPlayerNickname(idd)
							local first_letter = nickname:sub(1, 1)
							local last_name = nickname:match(".*_(.*)")
							if last_name then units = units .. first_letter .. "." .. last_name .. ' ' else units = units .. nickname .. ' ' end
						end
						return (units:gsub('%s+$', ''))
					else
						return ''
					end
				else
					return ''
				end
			else
				return ''
			end
		end
	},
	{
		key = "get_car_units_report",
		description = "Фраза о составе юнита для доклада",
		category = "Транспорт",
		mode = "all",
		func = function()
			local units = MODULE.Binder.tag.get_car_units()
			return units ~= '' and (' в составе юнита ' .. units) or ''
		end
	},
	-- Пост
	{
		key = "get_post_name",
		description = "Название вашего поста",
		category = "Пост",
		mode = "all",
		func = function() return MODULE.Post.name end
	},
	{
		key = "get_post_code",
		description = "Ваш текущий тен-код",
		category = "Пост",
		mode = "all",
		func = function() return MODULE.Post.code end
	},
	{
		key = "get_post_time",
		description = "Время на посту",
		category = "Пост",
		mode = "all",
		func = function()
			local hours = math.floor(MODULE.Post.time / 3600)
			local minutes = math.floor(( MODULE.Post.time % 3600) / 60)
			local secs = MODULE.Post.time % 60
			if hours > 0 then return string.format("%02d:%02d:%02d", hours, minutes, secs) else return string.format("%02d:%02d", minutes, secs) end
		end
	},
	{
		key = "get_post_format_time",
		description = "Время на посту словами",
		category = "Пост",
		mode = "all",
		func = function()
			local hours = math.floor(MODULE.Post.time / 3600)
			local minutes = math.floor((MODULE.Post.time % 3600) / 60)
			local secs = MODULE.Post.time % 60
			if hours > 0 then
				return string.format("%d часов %d минут %d секунд", hours, minutes, secs)
			elseif minutes > 0 then
				return string.format("%d минут %d секунд", minutes, secs)
			else
				return string.format("%d секунд(-ы)", secs)
			end
		end
	},
	-- Полиция
	{
		key = "get_form_su",
		description = "Запрос на выдачу розыска",
		category = "Полиция",
		mode = "police",
		func = function() return MODULE.SumMenu.form_su end
	},
	{
		key = "get_patrool_mark",
		description = "Маркировка патруля",
		category = "Полиция",
		mode = "police",
		func = function()
			local mark = MODULE.Patrool.marks[MODULE.Patrool.ComboMark[0] + 1]
			return mark .. '-' .. MODULE.Binder.tag.my_id()
		end
	},
	{
		key = "get_patrool_code",
		description = "Ваш текущий тен-код",
		category = "Полиция",
		mode = "police",
		func = function() return MODULE.Patrool.code end
	},
	{
		key = "get_patrool_time",
		description = "Время патруля",
		category = "Полиция",
		mode = "police",
		func = function()
			local hours = math.floor(MODULE.Patrool.time / 3600)
			local minutes = math.floor((MODULE.Patrool.time % 3600) / 60)
			local secs = MODULE.Patrool.time % 60
			if hours > 0 then return string.format("%02d:%02d:%02d", hours, minutes, secs) else return string.format("%02d:%02d", minutes, secs) end
		end
	},
	{
		key = "get_patrool_format_time",
		description = "Время патруля словами",
		category = "Полиция",
		mode = "police",
		func = function()
			local hours = math.floor(MODULE.Patrool.time / 3600)
			local minutes = math.floor((MODULE.Patrool.time % 3600) / 60)
			local secs = MODULE.Patrool.time % 60
			if hours > 0 then
				return string.format("%d часов %d минут %d секунд", hours, minutes, secs)
			elseif minutes > 0 then
				return string.format("%d минут %d секунд", minutes, secs)
			else
				return string.format("%d секунд(-ы)", secs)
			end
		end
	},
	-- Армия
	{
		key = "get_patrool_post",
		description = "Название поста патруля",
		category = "Армия",
		mode = "army",
		func = function() return MODULE.ArmyPatrool.post end
	},
	-- Пожарные
	{
		key = "get_fire_lvl",
		description = "Степень текущего пожара",
		category = "Пожарные",
		mode = "fd",
		func = function() return MODULE.Fires.lvl end
	},
	{
		key = "get_fire_location",
		description = "Локация текущего пожара",
		category = "Пожарные",
		mode = "fd",
		func = function() return MODULE.Fires.location end
	},
	-- БОЛЬНИЦА
	{
		key = "get_price_heal",
		description = "Цена лечения игрока",
		category = "Больница",
		mode = "hospital",
		func = function()
			if sampGetCurrentServerName():find("Vice City", 1, true) then return settings.mh.price.heal_vc else return settings.mh.price.heal end
		end
	},
	{
		key = "get_price_actorheal",
		description = "Цена лечения охранника",
		category = "Больница",
		mode = "hospital",
		func = function()
			if sampGetCurrentServerName():find("Vice City", 1, true) then return settings.mh.price.healactor_vc else return settings.mh.price.healactor end
		end
	},
	{
		key = "get_price_medosm",
		description = "Цена медосмотра",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.medosm
		end
	},
	{
		key = "get_price_mticket",
		description = "Цена военного билета",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.mticket
		end
	},
	{
		key = "get_price_healbad",
		description = "Цена лечения от ломки",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.healbad
		end
	},
	{
		key = "get_price_ant",
		description = "Цена антибиотиков",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.ant
		end
	},
	{
		key = "get_price_recept",
		description = "Цена рецепта",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.recept
		end
	},
	{
		key = "get_price_med7",
		description = "Цена медкарты (7 дней)",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.med7
		end
	},
	{
		key = "get_price_med14",
		description = "Цена медкарты (14 дней)",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.med14
		end
	},
	{
		key = "get_price_med30",
		description = "Цена медкарты (30 дней)",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.med30
		end
	},
	{
		key = "get_price_med60",
		description = "Цена медкарты (60 дней)",
		category = "Больница",
		mode = "hospital",
		func = function()
			return settings.mh.price.med60
		end
	},
	{
		key = "get_medcard_days",
		description = "Выбранный срок медкарты",
		category = "Больница",
		mode = "hospital",
		func = function()
			return MODULE.MedCard.days[0]
		end
	},
	{
		key = "get_medcard_status",
		description = "Статус медкарты",
		category = "Больница",
		mode = "hospital",
		func = function()
			return MODULE.MedCard.status[0]
		end
	},
	{
		key = "get_medcard_price",
		description = "Цена выбранной медкарты",
		category = "Больница",
		mode = "hospital",
		func = function()
			if MODULE.MedCard.days[0] == 0 then
				return settings.mh.price.med7
			elseif MODULE.MedCard.days[0] == 1 then
				return settings.mh.price.med14
			elseif MODULE.MedCard.days[0] == 2 then
				return settings.mh.price.med30
			elseif MODULE.MedCard.days[0] == 3 then
				return settings.mh.price.med60
			else
				return 1000
			end
		end
	},
	{
		key = "get_recepts",
		description = "Количество рецептов",
		category = "Больница",
		mode = "hospital",
		func = function()
			return MODULE.Recept.recepts[0]
		end
	},
	{
		key = "get_ants",
		description = "Количество антибиотиков",
		category = "Больница",
		mode = "hospital",
		func = function()
			return MODULE.Antibiotik.ants[0]
		end
	},
	-- Лицензии
	{
		key = "get_price_avto1",
		description = "Цена лицензии авто (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.avto1 end
	},
	{
		key = "get_price_avto2",
		description = "Цена лицензии авто (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.avto2 end
	},
	{
		key = "get_price_avto3",
		description = "Цена лицензии авто (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.avto3 end
	},
	{
		key = "get_price_moto1",
		description = "Цена лицензии мото (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.moto1 end
	},
	{
		key = "get_price_moto2",
		description = "Цена лицензии мото (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.moto2 end
	},
	{
		key = "get_price_moto3",
		description = "Цена лицензии мото (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.moto3 end
	},
	{
		key = "get_price_fish1",
		description = "Цена лицензии рыбалки (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.fish1 end
	},
	{
		key = "get_price_fish2",
		description = "Цена лицензии рыбалки (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.fish2 end
	},
	{
		key = "get_price_fish3",
		description = "Цена лицензии рыбалки (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.fish3 end
	},
	{
		key = "get_price_swim1",
		description = "Цена лицензии плавания (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.swim1 end
	},
	{
		key = "get_price_swim2",
		description = "Цена лицензии плавания (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.swim2 end
	},
	{
		key = "get_price_swim3",
		description = "Цена лицензии плавания (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.swim3 end
	},
	{
		key = "get_price_gun1",
		description = "Цена лицензии оружия (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.gun1 end
	},
	{
		key = "get_price_gun2",
		description = "Цена лицензии оружия (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.gun2 end
	},
	{
		key = "get_price_gun3",
		description = "Цена лицензии оружия (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.gun3 end
	},
	{
		key = "get_price_hunt1",
		description = "Цена лицензии охоты (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.hunt1 end
	},
	{
		key = "get_price_hunt2",
		description = "Цена лицензии охоты (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.hunt2 end
	},
	{
		key = "get_price_hunt3",
		description = "Цена лицензии охоты (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.hunt3 end
	},
	{
		key = "get_price_klad1",
		description = "Цена лицензии на клады (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.klad1 end
	},
	{
		key = "get_price_klad2",
		description = "Цена лицензии на клады (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.klad2 end
	},
	{
		key = "get_price_klad3",
		description = "Цена лицензии на клады (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.klad3 end
	},
	{
		key = "get_price_taxi1",
		description = "Цена лицензии такси (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.taxi1 end
	},
	{
		key = "get_price_taxi2",
		description = "Цена лицензии такси (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.taxi2 end
	},
	{
		key = "get_price_taxi3",
		description = "Цена лицензии такси (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.taxi3 end
	},
	{
		key = "get_price_mexa1",
		description = "Цена лицензии механика (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.mexa1 end
	},
	{
		key = "get_price_mexa2",
		description = "Цена лицензии механика (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.mexa2 end
	},
	{
		key = "get_price_mexa3",
		description = "Цена лицензии механика (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.mexa3 end
	},
	{
		key = "get_price_fly1",
		description = "Цена лицензии пилота (1)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.fly1 end
	},
	{
		key = "get_price_fly2",
		description = "Цена лицензии пилота (2)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.fly2 end
	},
	{
		key = "get_price_fly3",
		description = "Цена лицензии пилота (3)",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.fly3 end
	},
	{
		key = "get_price_train1",
		description = "Цена лицензии машиниста",
		category = "Лицензии",
		mode = "lc",
		func = function() return settings.lc.price.train1 end
	},
}
for _, tag in ipairs(MODULE.Binder.tags) do MODULE.Binder.tag[tag.key] = tag.func end
function get_binder_tag_examples()
	local cache = MODULE.Binder.tags_cache
	local now = imgui.GetTime()
	if now - cache.updated_at >= 1 then
		local examples = {}
		for _, tag in ipairs(MODULE.Binder.tags) do
			local example = ''
			if tag.func then
				local ok, result = pcall(tag.func)
				if ok and result then example = tostring(result) end
			end
			examples[tag.key] = u8(example)
		end
		cache.examples, cache.updated_at = examples, now
	end
	return cache.examples
end
---------------------------------------- MOONMONET & COLORS ----------------------------------------
function rgbToHex(rgb)
	return string.format("%02X%02X%02X", bit.band(bit.rshift(rgb, 16), 0xFF), bit.band(bit.rshift(rgb, 8), 0xFF), bit.band(rgb, 0xFF))
end
function color_to_float3(u32color)
    local temp = imgui.ColorConvertU32ToFloat4(u32color)
    return temp.z, temp.y, temp.x
end
if settings.ui.theme == 0 and monet_ok then
	message_color = settings.ui.moonmonet_color
	message_color_hex = '{' ..  rgbToHex(settings.ui.moonmonet_color) .. '}'
	MODULE.Main.msgcolor[0], MODULE.Main.msgcolor[1], MODULE.Main.msgcolor[2] = color_to_float3(settings.ui.moonmonet_color)
	MODULE.Main.mmcolor[0], MODULE.Main.mmcolor[1], MODULE.Main.mmcolor[2] = color_to_float3(settings.ui.moonmonet_color)
else
	if settings.ui.theme == 0 then
		print('Библиотека MoonMonet не найдена, используется стандартная Dark Theme')
		settings.ui.theme = 1
		MODULE.Main.theme[0] = 1
	end
	message_color = settings.ui.message_color
	message_color_hex = '{' ..  rgbToHex(settings.ui.message_color) .. '}'
	MODULE.Main.msgcolor[0], MODULE.Main.msgcolor[1], MODULE.Main.msgcolor[2] = color_to_float3(settings.ui.message_color)
	MODULE.Main.mmcolor[0], MODULE.Main.mmcolor[1], MODULE.Main.mmcolor[2] = color_to_float3(settings.ui.moonmonet_color)
	save_settings()
end
------------------------------------------ MIMGUI HOTKEY -------------------------------------------
local hotkeys = {}
if hotkey_ok and not isMode('') then
	hotkey.Text.NoKey = u8'< click and select keys >'
	hotkey.Text.WaitForKey = u8'< wait keys >'
	function getNameKeysFrom(keys)
		local result, keys = pcall(decodeJson, keys)
		if not result or type(keys) ~= 'table' then return '' end
		local keysStr = {}
		for _, keyId in ipairs(keys) do
			local keyName = vkeys_ok and vkeys.id_to_name(keyId) or ''
			table.insert(keysStr, keyName)
		end
		return table.concat(keysStr, ' + ') or ''
	end
	function loadHotkeys()
		MainMenuHotKey = hotkey.RegisterHotKey('Open MainMenu', false, decodeJson(settings.binds.mainmenu), function()
			MODULE.Main.Window[0] = not MODULE.Main.Window[0]
		end)
		CommandStopHotKey = hotkey.RegisterHotKey('Stop Command', false, decodeJson(settings.binds.command_stop), function() 
			sampProcessChatInput('/stop')
		end)
		FastMenuHotKey = hotkey.RegisterHotKey('Open FastMenu', false, decodeJson(settings.binds.fastmenu), function() 
			local valid, ped = getCharPlayerIsTargeting(PLAYER_HANDLE)
			if valid and doesCharExist(ped) then
				local result, id = sampGetPlayerIdByCharHandle(ped)
				if result and id ~= -1 and not MODULE.LeaderFastMenu.Window[0] then show_fast_menu(id) end
			end
		end)
		LeaderFastMenuHotKey = hotkey.RegisterHotKey('Open LeaderFastMenu', false, decodeJson(settings.binds.leader_fastmenu), function() 
			if modules.player.data.fraction_rank_number >= 9 then 
				local valid, ped = getCharPlayerIsTargeting(PLAYER_HANDLE)
				if valid and doesCharExist(ped) then
					local result, id = sampGetPlayerIdByCharHandle(ped)
					if result and id ~= -1 and not MODULE.FastMenu.Window[0] then show_leader_fast_menu(id) end
				end
			end
		end)
		ActionHotKey = hotkey.RegisterHotKey('Action Key', false, decodeJson(settings.binds.action), function()
			if MODULE.Binder.state.isPause and MODULE.CommandPause.Window[0] then
				MODULE.Binder.state.isPause = false
				MODULE.CommandPause.Window[0] = false
			elseif modules.player.data.fraction_rank_number >= 9 and MODULE.GiveRank.Window[0] then
				MODULE.GiveRank.Window[0] = false
			elseif MODULE.MedCard.Window[0] then
				MODULE.MedCard.Window[0] = false
			elseif MODULE.Recept.Window[0] then
				MODULE.Recept.Window[0] = false
			elseif MODULE.Antibiotik.Window[0] then
				MODULE.Antibiotik.Window[0] = false
			elseif MODULE.HealChat.bool and MODULE.HealChat.player_id and not sampIsCursorActive() then
				find_and_use_command("/heal {id}", MODULE.HealChat.player_id)
				MODULE.HealChat.bool = false
				MODULE.HealChat.player_id = nil
			end
		end)
		for _, command in ipairs(modules.commands.data.personal) do createHotkeyForCommand(command) end
		for _, command in ipairs(modules.commands.data.fraction.my) do createHotkeyForCommand(command) end
		for _, command in ipairs(modules.commands.data.fraction_manage.my) do createHotkeyForCommand(command) end
	end
	function removeHotkeyForCommand(commandName)
		local hotkeyName = commandName .. "HotKey"
		if hotkeys[hotkeyName] then
			hotkey.RemoveHotKey(hotkeyName)
			hotkeys[hotkeyName] = nil
		end
	end
	function createHotkeyForCommand(command)
		if command.bind == nil then command.bind = '[]' end
		local commandName = command.cmd
		if MODULE.CommandNames[commandName:lower()] ~= command then return end
		local hotkeyName = commandName .. "HotKey"
		removeHotkeyForCommand(commandName)
		if command.enable and command.arg == "" and command.bind ~= nil and command.bind ~= '{}' and command.bind ~= '[]' then
			hotkeys[hotkeyName] = hotkey.RegisterHotKey(hotkeyName, false, decodeJson(command.bind), function()
				if not sampIsCursorActive() and not sampIsDialogActive() then sampProcessChatInput('/' .. commandName) end
			end)
			print('Создан хоткей для команды /' .. commandName .. ' на клавишу ' .. getNameKeysFrom(command.bind))
			msg('Создан хоткей для команды ' .. message_color_hex .. '/' .. commandName .. ' {ffffff}на клавишу '  .. message_color_hex .. getNameKeysFrom(command.bind))
		end
	end
end
-------------------------------------------- RP WEAPON ---------------------------------------------
function initialize_weapon()
	local isFemale = (modules.player.data.sex == "Женщина")
	local data = modules.weapon.data
	data.byId = {}
    data.gunActions = {on = {}, off = {}, partOn = {}, partOff = {}}
    for i, weapon in pairs(data.list) do
        local rpTakeType = data.rpTakeNames[weapon.rpTake]
		local id = weapon.id
		data.byId[id] = weapon
        data.gunActions.partOn[id] = rpTakeType[1]
        data.gunActions.partOff[id] = rpTakeType[2]
        if id == 3 or (id > 15 and id < 19) or (id == 90 or id == 91) then
            data.gunActions.on[id] = isFemale and "сняла" or "снял"
        else
            data.gunActions.on[id] = isFemale and "достала" or "достал"
        end
        if id == 3 or (id > 15 and id < 19) or (id > 38 and id < 41) or (id == 90 or id == 91) then
            data.gunActions.off[id] = isFemale and "повесила" or "повесил"
        else
           	data.gunActions.off[id] = isFemale and "убрала" or "убрал"
        end
    end
end
function get_name_weapon(id)
    if modules.weapon.data and modules.weapon.data.byId and modules.weapon.data.byId[id] then return modules.weapon.data.byId[id].name end
    return "оружие"
end
function isExistsWeapon(id) return modules.weapon.data.byId[id] ~= nil end
function isEnableWeapon(id)
	local w = modules.weapon.data.byId[id]
	return w and w.enable or false
end
function handleNewWeapon(weaponId)
    msg('Обнаружено новое оружие с ID ' .. message_color_hex .. weaponId .. '{ffffff}. Ему автоматически назначено имя "оружие" и расположение "спина"')
    msg('Изменить название или расположение оружия вы можете в /helper - Ассистент - RP-отыгровка оружия')
    table.insert(modules.weapon.data.list, {id = weaponId, name = "оружие", enable = true, rpTake = 1})
	save_module('weapon')
    initialize_weapon()
end
function processWeaponChange(oldGun, nowGun)
	if not isExistsWeapon(oldGun) then handleNewWeapon(oldGun) end
	if not isExistsWeapon(nowGun) then handleNewWeapon(nowGun) end
    if not modules.weapon.data.gunActions.off[oldGun] or not modules.weapon.data.gunActions.on[nowGun] then
        msg('Инициализация оружия...')
		initialize_weapon()
		return
    end
    local actions = modules.weapon.data.gunActions
    if oldGun == 0 and nowGun == 0 then
        return
    elseif oldGun == 0 and not isEnableWeapon(nowGun) then
        return
    elseif nowGun == 0 and not isEnableWeapon(oldGun) then
        return
    elseif not isEnableWeapon(oldGun) and isEnableWeapon(nowGun) then
        sampSendChat(string.format("/me %s %s %s", actions.on[nowGun], get_name_weapon(nowGun), actions.partOn[nowGun]))
    elseif isEnableWeapon(oldGun) and not isEnableWeapon(nowGun) then
        sampSendChat(string.format("/me %s %s %s", actions.off[oldGun], get_name_weapon(oldGun), actions.partOff[oldGun]))
    elseif oldGun == 0 then
        sampSendChat(string.format("/me %s %s %s", actions.on[nowGun], get_name_weapon(nowGun), actions.partOn[nowGun]))
    elseif nowGun == 0 then
        sampSendChat(string.format("/me %s %s %s", actions.off[oldGun], get_name_weapon(oldGun), actions.partOff[oldGun]))
    elseif isEnableWeapon(oldGun) and isEnableWeapon(nowGun) then
		sampSendChat(string.format("/me %s %s %s, после чего %s %s %s",
			actions.off[oldGun],
			get_name_weapon(oldGun),
			actions.partOff[oldGun],
			actions.on[nowGun],
			get_name_weapon(nowGun),
			actions.partOn[nowGun]
		))
    end
end
-------------------------------------------- AUTO DOOR ---------------------------------------------
function sendKeyH()
	local state = MODULE.AutoDoor
	state.last_action = os.clock()
	if IS_MOBILE then
		local bs = raknetNewBitStream()
		raknetBitStreamWriteInt8(bs, 220)
		raknetBitStreamWriteInt8(bs, 63)
		raknetBitStreamWriteInt8(bs, 8)
		raknetBitStreamWriteInt32(bs, 7)
		raknetBitStreamWriteInt32(bs, -1)
		raknetBitStreamWriteInt32(bs, 0)
		raknetBitStreamWriteString(bs, "")
		raknetSendBitStreamEx(bs, 1, 7, 1)
		raknetDeleteBitStream(bs)
	elseif isCharInAnyCar(PLAYER_PED) then
		setGameKeyState(18, 255)
	else
		if not state.key_down and not isKeyDown(87) then
			state.key_down = true
			lua_thread.create(function()
				setVirtualKeyDown(72, true)
				wait(100)
				setVirtualKeyDown(72, false)
				state.key_down = false
			end)
		end
	end
end
function AutoDoor()
	local state = MODULE.AutoDoor
	if state.key_down then return end
	local now = os.clock()
	if now >= state.last_action and now - state.last_action < 1 then return end
	local px, py, pz = getCharCoordinates(PLAYER_PED)
	local gate_distance = isCharInAnyCar(PLAYER_PED) and 12 or 5
	for _, object in pairs(getAllObjects()) do
		if doesObjectExist(object) then
			local model = getObjectModel(object)
			local is_door = MODULE.AutoDoor.doors[model]
			if is_door or MODULE.AutoDoor.gates[model] then
				local ok, x, y, z = getObjectCoordinates(object)
				if ok then
					local distance = getDistanceBetweenCoords3d(px, py, pz, x, y, z)
					if is_door then
						if distance < 2 then
							local heading = getObjectHeading(object)
							if (heading > 179 and heading < 181) or (heading > 89 and heading < 91) or (heading > -1 and heading < 1) or (heading > 269 and heading < 271) then
								sendKeyH()
								return
							end
						end
					elseif distance < gate_distance then
						sendKeyH()
						return
					end
				end
			end
		end
	end
end
------------------------------------------- CAMHACK MODE -------------------------------------------
function camhack_on()
	MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ = getCharCoordinates(PLAYER_PED)
	setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
	MODULE.CamHack.angZ = getCharHeading(PLAYER_PED)
	MODULE.CamHack.angZ = MODULE.CamHack.angZ * -1.0
	MODULE.CamHack.angY = 0.0
	if camhack_control_type() == 0 then MODULE.CamHack.ControlWindow[0] = true end
	if camhack_control_type() == 0 or camhack_control_type() == 1 then lockPlayerControl(true) end
	MODULE.CamHack.active = true

end
function camhack_off()
	MODULE.CamHack.active = false
	MODULE.CamHack.angPlZ = MODULE.CamHack.angZ * -1.0
	restoreCameraJumpcut()
	setCameraBehindPlayer()
	if camhack_control_type() == 0 then MODULE.CamHack.ControlWindow[0] = false end
	if camhack_control_type() == 0 or camhack_control_type() == 1 then lockPlayerControl(false) end
	camhack_enable_hud()
end
function camhack_update()
	MODULE.CamHack.radZ, MODULE.CamHack.radY = math.rad(MODULE.CamHack.angZ), math.rad(MODULE.CamHack.angY)
	MODULE.CamHack.sinZ, MODULE.CamHack.cosZ = math.sin(MODULE.CamHack.radZ), math.cos(MODULE.CamHack.radZ)
	MODULE.CamHack.sinY, MODULE.CamHack.cosY = math.sin(MODULE.CamHack.radY), math.cos(MODULE.CamHack.radY)
	MODULE.CamHack.sinZ, MODULE.CamHack.cosZ, MODULE.CamHack.sinY = MODULE.CamHack.sinZ * MODULE.CamHack.cosY, MODULE.CamHack.cosZ * MODULE.CamHack.cosY, MODULE.CamHack.sinY * 1.0
	MODULE.CamHack.poiX, MODULE.CamHack.poiY, MODULE.CamHack.poiZ = MODULE.CamHack.posX + MODULE.CamHack.sinZ, MODULE.CamHack.posY + MODULE.CamHack.cosZ, MODULE.CamHack.posZ + MODULE.CamHack.sinY
	pointCameraAtPoint(MODULE.CamHack.poiX, MODULE.CamHack.poiY, MODULE.CamHack.poiZ, 2)
end
function camhack_foward()
	MODULE.CamHack.radZ = math.rad(MODULE.CamHack.angZ)
	MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
	MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
	MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
	MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
	MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
	MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.cosY
	MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.cosY
	MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
	MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
	MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
	MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
	MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
	MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
	setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_back()
	MODULE.CamHack.curZ = MODULE.CamHack.angZ + 180.0
	MODULE.CamHack.curY = MODULE.CamHack.angY * -1.0
	MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
	MODULE.CamHack.radY = math.rad(MODULE.CamHack.curY)
	MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
	MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
	MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
	MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
	MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.cosY
	MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.cosY
	MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
	MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
	MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
	MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
	MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
	MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
	setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_left()
	MODULE.CamHack.curZ = MODULE.CamHack.angZ - 90.0
	MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
	MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
	MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
	MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
	MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
	MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
	MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
	MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
	setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_right()
	MODULE.CamHack.curZ = MODULE.CamHack.angZ + 90.0
	MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
	MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
	MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
	MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
	MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
	MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
	MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
	MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
	setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_up()
	MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.speed
	setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_down()
	MODULE.CamHack.posZ = MODULE.CamHack.posZ - MODULE.CamHack.speed
	setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_left_foward()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ - 45.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_left_back()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ - 135.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_right_foward()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ + 45.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_right_back()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ + 135.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_left_up()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ - 45.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
	MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.speed
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_left_down()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ - 135.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
	MODULE.CamHack.posZ = MODULE.CamHack.posZ - MODULE.CamHack.speed
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_right_up()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ + 45.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY +MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
	MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.speed
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_right_down()
    MODULE.CamHack.curZ = MODULE.CamHack.angZ + 135.0
    MODULE.CamHack.radZ = math.rad(MODULE.CamHack.curZ)
    MODULE.CamHack.radY = math.rad(MODULE.CamHack.angY)
    MODULE.CamHack.sinZ = math.sin(MODULE.CamHack.radZ)
    MODULE.CamHack.cosZ = math.cos(MODULE.CamHack.radZ)
    MODULE.CamHack.sinY = math.sin(MODULE.CamHack.radY)
    MODULE.CamHack.cosY = math.cos(MODULE.CamHack.radY)
    MODULE.CamHack.sinZ = MODULE.CamHack.sinZ * MODULE.CamHack.speed
    MODULE.CamHack.cosZ = MODULE.CamHack.cosZ * MODULE.CamHack.speed
    MODULE.CamHack.sinY = MODULE.CamHack.sinY * MODULE.CamHack.speed
    MODULE.CamHack.posX = MODULE.CamHack.posX + MODULE.CamHack.sinZ
    MODULE.CamHack.posY = MODULE.CamHack.posY + MODULE.CamHack.cosZ
    MODULE.CamHack.posZ = MODULE.CamHack.posZ + MODULE.CamHack.sinY
	MODULE.CamHack.posZ = MODULE.CamHack.posZ - MODULE.CamHack.speed
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, 0.0, 0.0)
end
function camhack_speed_plus()
	MODULE.CamHack.speed = MODULE.CamHack.speed + 0.01
	printStringNow("Camera Speed: ".. MODULE.CamHack.speed, 1000)
end
function camhack_speed_minus()
	MODULE.CamHack.speed = MODULE.CamHack.speed - 0.01
	if MODULE.CamHack.speed < 0.01 then MODULE.CamHack.speed = 0.01 end
	printStringNow("Camera Speed: " .. MODULE.CamHack.speed, 1000)
end
function camhack_enable_hud()
	displayRadar(true)
	displayHud(true)
end
function camhack_disable_hud()
	displayRadar(false)
	displayHud(false)
end
function camhack_angle_left()
    local angle = 1 + MODULE.CamHack.speed / 10
    MODULE.CamHack.angZ = (MODULE.CamHack.angZ - angle) % 360.0
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, MODULE.CamHack.angY, MODULE.CamHack.angZ)
end
function camhack_angle_right()
    local angle = 1 + MODULE.CamHack.speed / 10
    MODULE.CamHack.angZ = (MODULE.CamHack.angZ + angle) % 360.0
    setFixedCameraPosition(MODULE.CamHack.posX, MODULE.CamHack.posY, MODULE.CamHack.posZ, 0.0, MODULE.CamHack.angY, MODULE.CamHack.angZ)
end
function camhack_control_type() return (not IS_MOBILE and hotkey_ok) and 1 or 0 end
function camhack_input_allowed()
	return not MODULE.Main.Window[0] and not sampIsChatInputActive() and not sampIsDialogActive() and not isSampfuncsConsoleActive() and not sampIsCursorActive()
end
function camhack_activate()
	if not settings.general.camhack then
		msg('Включите свободную камеру в /helper - Ассистент.')
		return
	end
	if not sampIsLocalPlayerSpawned() then return end
	camhack_on()
end
function clear_camhack_hotkeys()
	local state = MODULE.CamHack
	if hotkey_ok and not IS_MOBILE then
		for key in pairs(state.hotkeys) do hotkey.RemoveHotKey('ArizonaHelperCamHack_' .. key) end
	end
	state.hotkeys = {}
	state.keys = {}
end
function sync_camhack_settings()
	local state = MODULE.CamHack
	if not settings.general.camhack then
		if state.active then camhack_off() end
		state.ControlWindow[0] = false
	end
	clear_camhack_hotkeys()
	if not settings.general.camhack or camhack_control_type() ~= 1 then return end
	for _, spec in ipairs(state.bind_specs) do
		local key = spec.key
		local ok, codes = pcall(decodeJson, modules.camhack.data.binds[key] or '[]')
		if not ok or type(codes) ~= 'table' then codes = {} end
		state.keys[key] = codes
		state.hotkeys[key] = hotkey.RegisterHotKey('ArizonaHelperCamHack_' .. key, false, codes, function()
			if key == 'hud' and settings.general.camhack and state.active and camhack_control_type() == 1 and camhack_input_allowed() then
				modules.camhack.data.general.hud = not modules.camhack.data.general.hud
				save_module('camhack')
			end
		end)
	end
end
function camhack_hotkey_down(key)
	local codes = MODULE.CamHack.keys[key]
	if not codes or #codes == 0 then return false end
	for _, code in ipairs(codes) do if type(code) ~= 'number' or not isKeyDown(code) then return false end end
	return true
end
function camhack_tick()
	local state = MODULE.CamHack
	if not settings.general.camhack then
		if state.active then camhack_off() end
		return
	end
	if state.active then
		if not sampIsLocalPlayerSpawned() then camhack_off() return end
		camhack_update()
		if modules.camhack.data.general.hud then camhack_enable_hud() else camhack_disable_hud() end
		if camhack_control_type() == 1 and camhack_input_allowed() then
			MODULE.CamHack.offMouX, MODULE.CamHack.offMouY = getPcMouseMovement()
			MODULE.CamHack.angZ = (MODULE.CamHack.angZ + MODULE.CamHack.offMouX/4.0) % 360.0
			MODULE.CamHack.angY = math.min(89.0, math.max(-89.0, MODULE.CamHack.angY + MODULE.CamHack.offMouY/4.0))
			camhack_update()
			if camhack_hotkey_down('foward') then camhack_foward() end
			camhack_update()
			if camhack_hotkey_down('back') then camhack_back() end
			camhack_update()
			if camhack_hotkey_down('left') then camhack_left() end
			camhack_update()
			if camhack_hotkey_down('right')then camhack_right() end
			camhack_update()
			if camhack_hotkey_down('right_foward') then camhack_right_foward() end
			camhack_update()
			if camhack_hotkey_down('left_foward') then camhack_left_foward() end
			camhack_update()
			if camhack_hotkey_down('up') then camhack_up() end
			camhack_update()
			if camhack_hotkey_down('down') then camhack_down() end
			camhack_update()
			if modules.camhack.data.general.hud then camhack_enable_hud() else camhack_disable_hud() end
			if camhack_hotkey_down('speed_plus') then camhack_speed_plus() end
			if camhack_hotkey_down('speed_minus') then camhack_speed_minus() end

			if camhack_hotkey_down('disable') then camhack_off() end
		end
	elseif camhack_control_type() == 1 and camhack_input_allowed() and camhack_hotkey_down('activate') then
		camhack_activate()
	end
end
-------------------------------------------- VARIABLES ---------------------------------------------
local isUpdateChecked = false
local font = renderCreateFont('Arial', 15, 1)
-------------------------------------------- FUNCTIONS ---------------------------------------------
function msg(text) sampAddChatMessage('[Arizona Helper] {ffffff}' .. text, message_color) end
function main()

	if not isSampLoaded() or not isSampfuncsLoaded() then return end
    while not isSampAvailable() do wait(0) end

	local start_check_update = os.clock()
	check_update()
	while not isUpdateChecked do
		wait(0)
		if (os.clock() - start_check_update > 3) and not MODULE.Update.Window[0] then
			print('Превышено время ожидания! Запускаю хелпер...')
			isUpdateChecked = true
		end
	end

	check_resources()
	delete_old_helpers()

	if settings.general.fraction_type == '' then
		repeat wait(0) until sampIsLocalPlayerSpawned()
		MODULE.Initial.Window[0] = true
		return
	end

	initialize_commands()
	initialize_vehicles()
	initialize_weapon()

	if hotkey_ok then loadHotkeys() end
	sync_camhack_settings()
	if IS_MOBILE then render_buttons() end

	if not sampIsLocalPlayerSpawned() then
		msg('Для полной загрузки хелпера войдите на сервер.')
		repeat wait(0) until sampIsLocalPlayerSpawned()
	end

	if settings.general.piemenu then MODULE.PieMenu.Window[0] = true end

	if jit.arch == 'arm' and memory_ok then
		-- monetloader x32 fpsunlock by @bymaga0
		memory.setint8(MONET_GTASA_BASE + 0x5E49EE, 0x00, true)
		memory.setint8(MONET_GTASA_BASE + 0x5E49EE + 1, 0xBF, true)
	end

	load_users()

	msg('Загрузка хелпера успешно завершена!')
	show_notify('info', 'Arizona Helper', "Загрузка хелпера успешно завершена!", 3000)
	print('Полная загрузка хелпера успешно завершена!')
	if (isMode('police') or isMode('fbi')) and settings.mj.auto_bodycam then sampSendChat('/bodycamera') end

	local keyMessage = (hotkey_ok and settings.binds.mainmenu) and ('нажмите ' .. message_color_hex .. getNameKeysFrom(settings.binds.mainmenu) .. ' {ffffff}или ')
	msg('Для открытия меню хелпера ' .. (keyMessage or '') .. 'введите команду ' .. message_color_hex .. '/helper')

	-- Фикс получения ID на мобильном лаунчере из-за сломанного Open MP & MonetLoader
	if IS_MOBILE and modules.player.data.nick ~= '' then CHECK_ID = true sampSendChat('/id ' .. modules.player.data.nick) end

	-- Сбор аналитики (версия, сервер, тип фракции, устройство мобайл/пк)
	if settings.general.analytics then sendAnalytics() end

	while true do
		wait(0)

		if settings.general.time_weather and (MODULE.TimeWeather.time == -1 or MODULE.TimeWeather.weather == -1) then
			local data = modules.time_weather.data
			if MODULE.TimeWeather.weather == -1 then forceWeatherNow((tonumber(data.my_weather) == 8 or tonumber(data.my_weather) == 16) and 1 or data.my_weather) end
			if MODULE.TimeWeather.time == -1 then setTimeOfDay(data.my_time, 0) end
		end

		if MODULE.FOV.enabled then
			cameraSetLerpFov(settings.general.fov, 101.0, 1000, IS_MOBILE and true or 1)
			MODULE.FOV.active = true
		elseif MODULE.FOV.active then
			cameraSetLerpFov(101.0, 101.0, 1000, IS_MOBILE and true or 1)
			MODULE.FOV.active = false
		end

		if settings.general.camhack then camhack_tick() end

		if settings.general.auto_door and (IS_MOBILE or (not sampIsChatInputActive() and not sampIsDialogActive() and not isSampfuncsConsoleActive() and not sampIsCursorActive())) then
			pcall(AutoDoor)
		end

		if IS_MOBILE and settings.general.mobile_fastmenu_button then
			if not MODULE.FastMenu.Window[0] and not MODULE.FastMenuPlayers.Window[0] and #get_players() > 0 then
				MODULE.FastMenuButton.Window[0] = true
			else
				MODULE.FastMenuButton.Window[0] = false
			end
		end

		if MODULE.Post.active then
			MODULE.Post.time = os.difftime(os.time(), MODULE.Post.start_time)
		end

		if settings.general.crosshair and isActiveCrosshairMode() then
			local cam_x, cam_y, cam_z = getActiveCameraCoordinates()
            local width, height = convertGameScreenCoordsToWindowScreenCoords(IS_MOBILE and 332.4 or 339.5, IS_MOBILE and 194.6 or 179.2)
            local cross_x, cross_y, cross_z = convertScreenCoordsToWorld3D(width, height, 150)
            local result, pointer = processLineOfSight(cam_x, cam_y, cam_z, cross_x, cross_y, cross_z, false, false, true, false, false, false, false)
            if result then
				local localx, localy, localz = pointer.pos[1], pointer.pos[2], pointer.pos[3]
                if isLineOfSightClear(cam_x, cam_y, cam_z, localx, localy, localz, true, true, false, true, true) then
                    if pointer.entityType == 3 and pointer.entity ~= getCharPointer(PLAYER_PED) then
						if modules.crosshair.data.check_weapon_range then
							local currentWeaponID = getCurrentCharWeapon(PLAYER_PED)
							local ppx, ppy, ppz = getCharCoordinates(PLAYER_PED)
							MODULE.Crosshair.distance = getDistanceBetweenCoords3d(ppx, ppy, ppz, localx, localy, localz)
							local weapon = modules.weapon.data.byId[currentWeaponID]
							if weapon and weapon.range then
								MODULE.Crosshair.currentWeaponRange = weapon.range + (modules.crosshair.data.is_legendary_stripe and 8 or 0)
								if MODULE.Crosshair.distance <= MODULE.Crosshair.currentWeaponRange then
									changeCrosshairColor(modules.crosshair.data.enemy_color)
								else
									changeCrosshairColor(modules.crosshair.data.standart_color)
								end
								if modules.crosshair.data.show_weapon_range then
									local color = (MODULE.Crosshair.distance <= MODULE.Crosshair.currentWeaponRange) and 0xFF00FF00 or 0xFFFF0000
									renderFontDrawText(font, string.format("%.1f / %.1f", MODULE.Crosshair.distance, MODULE.Crosshair.currentWeaponRange), width - 60, height + 55, color)
								end
							end
						else
							changeCrosshairColor(modules.crosshair.data.enemy_color)
						end
					end
				else
					changeCrosshairColor(modules.crosshair.data.standart_color)
                end
            else
                changeCrosshairColor(modules.crosshair.data.standart_color)
            end
		end

		if not IS_MOBILE and settings.general.scoreboard and sampIsScoreboardOpen() then sampToggleScoreboard(false) end

		if isMode('police') or isMode('fbi') then
			if MODULE.Patrool.active then
				MODULE.Patrool.time = os.difftime(os.time(), MODULE.Patrool.start_time)
				if isCharInAnyCar(PLAYER_PED) then
					local currentSirenState = isCarSirenOn(storeCarCharIsInNoSave(PLAYER_PED))
					if firstCheck then
						lastSirenState = currentSirenState
						firstCheck = false
					end
					if currentSirenState ~= lastSirenState then
						lastSirenState = currentSirenState
						local newCode = currentSirenState and {'CODE 3', 4} or {'CODE 4', 5}
						msg("Проблесковые маячки " .. (currentSirenState and "активированы (CODE 3)." or "деактивированы (CODE 4)."))
						MODULE.Patrool.ComboCode[0] = newCode[2]
						MODULE.Patrool.code = newCode[1]
					end
				end
			end
		end

		if settings.general.rp_weapon then
			local current = getCurrentCharWeapon(PLAYER_PED)
			if modules.weapon.data.nowGun ~= current then
				modules.weapon.data.oldGun = modules.weapon.data.nowGun
				modules.weapon.data.nowGun = current
				processWeaponChange(modules.weapon.data.oldGun, current)
			end
        end
		
		if MODULE.CruiseControl.wait_point then
			local bool, x, y, z = getTargetBlipCoordinates()
			if bool then
				local point = {x = x, y = y, z = z}
				if not isCharInAnyCar(PLAYER_PED) then
					MODULE.CruiseControl.wait_point = false
					msg('Вы покинули автомобиль!')
				else
					local vehicle = storeCarCharIsInNoSave(PLAYER_PED)
					if getDriverOfCar(vehicle) ~= PLAYER_PED then
						MODULE.CruiseControl.wait_point = false
						msg('Вы должны быть на месте водителя, а не пасажира!')
					else
						MODULE.CruiseControl.point = point
						MODULE.CruiseControl.vehicle = vehicle
						MODULE.CruiseControl.wait_point = false
						msg('Координаты места назначения успешно получены!')
						while isGamePaused() or isPauseMenuActive() do wait(0) end
						MODULE.CruiseControl.active = true
					end
				end
			end
		end
		if MODULE.CruiseControl.active then
			local function stop()
				MODULE.CruiseControl.active = false
				clearCharTasks(PLAYER_PED)
				if isCharInAnyCar(PLAYER_PED) then
					local current_vehicle = storeCarCharIsInNoSave(PLAYER_PED)
					if current_vehicle == MODULE.CruiseControl.vehicle and getDriverOfCar(current_vehicle) == PLAYER_PED then
						taskWarpCharIntoCarAsDriver(PLAYER_PED, current_vehicle)
					end
				end
				MODULE.CruiseControl.vehicle = nil
			end
			if not isCharInAnyCar(PLAYER_PED) or storeCarCharIsInNoSave(PLAYER_PED) ~= MODULE.CruiseControl.vehicle or getDriverOfCar(MODULE.CruiseControl.vehicle) ~= PLAYER_PED then
				msg('Вы должны находиться в транспортном средстве!')
				stop()
			elseif not isCarEngineOn(storeCarCharIsInNoSave(PLAYER_PED)) then
				msg('Двигатель вашего транспортного средства заглох!')
				stop()
			elseif locateCharInCar2d(PLAYER_PED, MODULE.CruiseControl.point.x, MODULE.CruiseControl.point.y, 15, 15, false) then
				stop()
			else
				taskCarDriveToCoord(PLAYER_PED, storeCarCharIsInNoSave(PLAYER_PED), MODULE.CruiseControl.point.x, MODULE.CruiseControl.point.y, MODULE.CruiseControl.point.z, 28, 0, 0, 2)
			end
		end

	end

end
function is_command_name_available(name, owner)
	local key = name:lower()
	local registered = MODULE.CommandNames[key]
	if registered and registered ~= owner then return false end
	local data = modules.commands.data
	for _, list in ipairs({data.personal, data.fraction.my, data.fraction_manage.my}) do
		for _, command in ipairs(list) do if command ~= owner and command.cmd:lower() == key then return false end end
	end
	return true
end
function unregister_command(name, owner)
	local key = name:lower()
	if MODULE.CommandNames[key] ~= owner then return false end
	sampUnregisterChatCommand(name)
	MODULE.CommandNames[key] = nil
	if hotkey_ok and not IS_MOBILE then removeHotkeyForCommand(name) end
	return true
end
function can_run_binder_command()
	if MODULE.Binder.state.isActive then
		msg('Дождитесь завершения предыдущей команды.')
		play_sound()
		return false
	end
	return true
end
function wait_binder_delay(duration, completed, total)
	local waited = 0
	while waited < duration and not MODULE.Binder.state.isStop do
		if MODULE.DEBUG then
			local remaining = math.max(0, duration - waited) / 1000
			printStringNow(string.format("%d/%d - %.1fs", completed, total, remaining), 105)
		end
		wait(100)
		waited = waited + 100
	end
end
function register_command(chat_cmd, cmd_arg, cmd_text, cmd_waiting, owner)
	local key = chat_cmd:lower()
	if key == '' or (MODULE.CommandNames[key] and MODULE.CommandNames[key] ~= owner) then
		msg('Команда /' .. chat_cmd .. ' уже используется; повторная регистрация пропущена.')
		return false
	end
	local registered = sampRegisterChatCommand(chat_cmd, function(args)
		if can_run_binder_command() then
			if MODULE.Binder.state.isStop then MODULE.Binder.state.isStop = false end
			local arg_check = false
			local id, number, arg
			local modifiedText = cmd_text:gsub('&', string.char(1))
			local function apply_nick_formats(id)
				modifiedText = modifiedText:gsub('%{get_nick%(%{id%}%)%}', sampGetPlayerNickname(id) or "")
				modifiedText = modifiedText:gsub('%{get_rp_nick%(%{id%}%)%}', sampGetPlayerNickname(id):gsub('_',' ') or "")
				modifiedText = modifiedText:gsub('%{get_ru_nick%(%{id%}%)%}', translate(sampGetPlayerNickname(id)) or "")
			end
			if cmd_arg == '{arg}' then
				if args and args ~= '' then
					modifiedText = modifiedText:gsub('{arg}', function() return args or "" end)
					arg_check = true
				else
					msg('Используйте ' .. message_color_hex .. '/' .. chat_cmd .. ' [любое значение]')
					play_sound()
				end
			elseif cmd_arg == '{id}' then
				if isParamSampID(args) then
					id = tonumber(args)
					apply_nick_formats(id)
					modifiedText = modifiedText:gsub('%{id%}', id or "")
					arg_check = true
				else
					msg('Используйте ' .. message_color_hex .. '/' .. chat_cmd .. ' [ID игрока]')
					play_sound()
				end
			elseif cmd_arg == '{id} {arg}' then
				if args and args ~= '' then
					id, arg = args:match('^(%d+)%s+(.+)$')
					if isParamSampID(id) and arg then
						id = tonumber(id)
						apply_nick_formats(id)
						modifiedText = modifiedText:gsub('%{id%}', id or "")
						modifiedText = modifiedText:gsub('%{arg%}', function() return arg or "" end)
						arg_check = true
					else
						msg('Используйте ' .. message_color_hex .. '/' .. chat_cmd .. ' [ID игрока] [любое значение]')
						play_sound()
					end
				else
					msg('Используйте ' .. message_color_hex .. '/' .. chat_cmd .. ' [ID игрока] [любое значение]')
					play_sound()
				end
            elseif cmd_arg == '{id} {number} {arg}' then
				if args and args ~= '' then
					id, number, arg = args:match('^(%d+)%s+(%d+)%s+(.+)$')
					if isParamSampID(id) and number and arg then
						id = tonumber(id)
						apply_nick_formats(id)
						modifiedText = modifiedText:gsub('%{id%}', id or "")
						modifiedText = modifiedText:gsub('%{number%}', number or "")
                        modifiedText = modifiedText:gsub('%{arg%}', function() return arg or "" end)
						arg_check = true
					else
						msg('Используйте ' .. message_color_hex .. '/' .. chat_cmd .. ' [ID игрока] [любое число] [любое значение]')
						play_sound()
					end
				else
					msg('Используйте ' .. message_color_hex .. '/' .. chat_cmd .. ' [ID игрока] [любое число] [любое значение]')
					play_sound()
				end
			elseif cmd_arg == '' then
				arg_check = true
			end
			if arg_check then
				local report_prefix = chat_cmd == 'doklad_post_stop' and 'get_post_' or chat_cmd == 'doklad_patrool_stop' and 'get_patrool_'
				if report_prefix then
					modifiedText = modifiedText:gsub('{(' .. report_prefix .. '[%w_]+)}', function(tag)
						local replacement = MODULE.Binder.tag[tag]
						return replacement and replacement() or '{' .. tag .. '}'
					end)
				end
				lua_thread.create(function()
					MODULE.Binder.state.isActive = true
					MODULE.Binder.state.isPause = false
					if cmd_text:find('&.+&') then info_stop_command() end
					local lines = {}
					for line in string.gmatch(modifiedText, "[^" .. string.char(1) .. "]+") do table.insert(lines, line) end
					local ui_action = false
					local explicit_wait = false
					for line_index, line in ipairs(lines) do
						local use_explicit_wait = explicit_wait
						explicit_wait = false
						if MODULE.Binder.state.isStop then 
							MODULE.Binder.state.isStop = false 
							MODULE.Binder.state.isActive = false
							if IS_MOBILE and settings.general.mobile_stop_button then MODULE.CommandStop.Window[0] = false end
							msg('Отыгровка команды /' .. chat_cmd .. " успешно остановлена!") 
							break
						elseif line == "{pause}" then
							msg('Команда /' .. chat_cmd .. ' поставлена на паузу!')
							if not IS_MOBILE then
								if hotkey_ok and settings.binds.action then
									msg('Для продолжения нажмите ' .. message_color_hex .. getNameKeysFrom(settings.binds.action) .. ' {ffffff}или вызовите курсор открыв чат (T/F6)')
								else
									msg('Для продолжения вызовите курсор открыв чат (T/F6)')
								end
							end
							MODULE.Binder.state.isPause = true
							MODULE.CommandPause.Window[0] = true
							while MODULE.Binder.state.isPause do wait(0) end
							if not MODULE.Binder.state.isStop then
								msg('Продолжаю отыгровку команды /' .. chat_cmd)	
							end	
						elseif line == '{show_medcard_menu}' then
							ui_action = true
							MODULE.MedCard.player_id = tonumber(id)
							MODULE.MedCard.Window[0] = true
							while MODULE.MedCard.Window[0] do wait(0) end
						elseif line == '{show_recept_menu}' then
							ui_action = true
							MODULE.Recept.player_id = tonumber(id)
							MODULE.Recept.Window[0] = true
							while MODULE.Recept.Window[0] do wait(0) end
						elseif line == '{show_ant_menu}' then
							ui_action = true
							MODULE.Antibiotik.player_id = tonumber(id)
							MODULE.Antibiotik.Window[0] = true
							while MODULE.Antibiotik.Window[0] do wait(0) end
						elseif line == '{show_rank_menu}' then
							ui_action = true
							MODULE.GiveRank.player_id = tonumber(id)
							MODULE.GiveRank.Window[0] = true
							while MODULE.GiveRank.Window[0] do wait(0) end
						elseif line == '{lmenu_vc_vize}' then
							MODULE.LeadTools.vc_vize.player_id = tonumber(id)
							MODULE.LeadTools.vc_vize.bool = true
							sampSendChat("/lmenu")
						elseif line == '{give_platoon}' then
							MODULE.LeadTools.platoon.player_id = tonumber(id)
							MODULE.LeadTools.platoon.check = true
							sampSendChat("/platoon")
						elseif line == '{lmenu_spcar}' then
							MODULE.LeadTools.spawncar = true
							sampSendChat("/lmenu")
						elseif line:find('%{sellrank%((%d+)%)%}') then
							MODULE.LeadTools.sell_rank.player_id = tonumber(string.match(line, '(%d+)'))
							MODULE.LeadTools.sell_rank.checker = true
							sampSendChat('/lmenu')
						elseif line:find('{wait%((%d+)%)}') then
							wait_binder_delay(tonumber(string.match(line, '{wait%((%d+)%)}')), line_index - 1, #lines)
							explicit_wait = true
						elseif not MODULE.Binder.state.isStop then
							if line_index ~= 1 and not ui_action and not use_explicit_wait then
								wait_binder_delay(cmd_waiting * 1000, line_index - 1, #lines)
							end
							if ui_action then ui_action = false end
							if not MODULE.Binder.state.isStop then 
								if line == '{screenshot}' then
									save_screenshot()
								else
									for tag, replacement in pairs(MODULE.Binder.tag) do
										if line:find("{" .. tag .. "}") then
											local success, result = pcall(string.gsub, line, "{" .. tag .. "}", function() return replacement() end)
											if success then line = result end
										end
									end
									if MODULE.DEBUG then sampAddChatMessage('[Отправка в чат] {ffffff}' .. line) end
									sampSendChat(line)
								end
							end
						end
					end
					MODULE.Binder.state.isActive = false
					if IS_MOBILE and settings.general.mobile_stop_button then MODULE.CommandStop.Window[0] = false end
				end)
			end
		end
	end)
	if registered then MODULE.CommandNames[key] = owner end
	return registered
end
function info_stop_command()
	if IS_MOBILE and settings.general.mobile_stop_button then
		msg('Для остановки отыгровки используйте команду ' .. message_color_hex .. '/stop {ffffff}или кнопку в нижней части экрана.')
		MODULE.CommandStop.Window[0] = true
	elseif hotkey_ok and settings.binds.command_stop then
		msg('Для остановки отыгровки используйте команду ' .. message_color_hex .. '/stop {ffffff}или нажмите ' .. message_color_hex .. getNameKeysFrom(settings.binds.command_stop) .. '{ffffff}.')
	else
		msg('Для остановки отыгровки используйте команду ' .. message_color_hex .. '/stop{ffffff}.')
	end
end
function find_and_use_command(cmd, cmd_arg)
	for _, command in ipairs(modules.commands.data.personal) do
		if command.enable and command.text:find(cmd) then
			sampProcessChatInput("/" .. command.cmd .. " " .. cmd_arg)
			return
		end
	end
	for _, command in ipairs(modules.commands.data.fraction.my) do
		if command.enable and command.text:find(cmd) then
			sampProcessChatInput("/" .. command.cmd .. " " .. cmd_arg)
			return
		end
	end 
	for _, command in ipairs(modules.commands.data.fraction_manage.my) do
		if command.enable and command.text:find(cmd) then
			sampProcessChatInput("/" .. command.cmd .. " " .. cmd_arg)
			return
		end
	end
	msg('Не удалось найти бинд этой команды! Попробуйте сбросить настройки хелпера.')
	play_sound()
end
function initialize_commands()
	sampRegisterChatCommand("helper", function()
		MODULE.Main.Window[0] = not MODULE.Main.Window[0]
	end)
	sampRegisterChatCommand("binder", function()
		MODULE.Main.Window[0] = true
		msg('Биндер находится во вкладке "Команды" - "Личные (биндер)".')
	end)
	sampRegisterChatCommand("hm", show_fast_menu)
	sampRegisterChatCommand('cam', function()
		if MODULE.CamHack.active then camhack_off() else camhack_activate() end
	end)
	sampRegisterChatCommand("fov", function(arg)
		local fov = tonumber(tostring(arg or ''):match('^(%d+)$'))
		if not fov or (fov ~= 0 and (fov < 20 or fov > 135)) then
			msg('Используйте /fov [20-135] или /fov 0 для отключения')
			return
		end
		settings.general.fov = fov
		MODULE.FOV.enabled = fov ~= 0
		save_settings()
		msg(fov == 0 and 'Изменение FOV отключено.' or ('FOV установлен: ' .. fov .. '. Для отключения используйте /fov 0'))
	end)
	if settings.general.time_weather then
		sampRegisterChatCommand('st', function(arg)
			if not settings.general.time_weather then return end
			local hour = tonumber(tostring(arg or ''):match('^(%d+)$'))
			if not hour or hour > 23 then
				msg('Используйте /st [0-23]')
				return
			end
			modules.time_weather.data.my_time = hour
			MODULE.TimeWeather.time = -1
			save_module('time_weather')
			msg('Время установлено: ' .. hour .. ':00.')
		end)
		sampRegisterChatCommand('bt', function()
			if not settings.general.time_weather then return end
			local data = modules.time_weather.data
			data.block_time = not data.block_time
			MODULE.TimeWeather.time = data.block_time and -1 or data.my_time
			save_module('time_weather')
			msg(data.block_time and 'Сервер больше не будет менять ваше время!' or 'Теперь сервер может менять ваше время!')
		end)
		sampRegisterChatCommand('sw', function(arg)
			if not settings.general.time_weather then return end
			local weather = tonumber(tostring(arg or ''):match('^(%d+)$'))
			if weather == 8 or weather == 16 then
				msg('Погода ' .. weather .. ' запрещена: вызывает вылет игры.')
				return
			end
			if not weather or weather > 45 then
				msg('Используйте /sw [0-45], кроме 8 и 16')
				return
			end
			modules.time_weather.data.my_weather = weather
			MODULE.TimeWeather.weather = -1
			save_module('time_weather')
			msg('Погода установлена: ' .. weather .. '.')
		end)
		sampRegisterChatCommand('bw', function()
			if not settings.general.time_weather then return end
			local data = modules.time_weather.data
			data.block_weather = not data.block_weather
			MODULE.TimeWeather.weather = data.block_weather and -1 or data.my_weather
			save_module('time_weather')
			msg(data.block_weather and 'Сервер больше не будет менять вашу погоду!' or 'Теперь сервер может менять вашу погоду!')
		end)
	end
	if not IS_MOBILE and modules.player.data.fraction_rank_number >= 6 then
		sampRegisterChatCommand('frp', function()
			lua_thread.create(function()
				local _, my_id = sampGetPlayerIdByCharHandle(PLAYER_PED)
				for _, ped in pairs(getAllChars()) do
					if modules.player.data.fraction_rank_number < 6 then return end
					if ped ~= PLAYER_PED and doesCharExist(ped) then
						local found, id = sampGetPlayerIdByCharHandle(ped)
						if found and id ~= my_id and id ~= -1 and sampIsPlayerConnected(id) then
							local x, y, z = getCharCoordinates(ped)
							local mx, my, mz = getCharCoordinates(PLAYER_PED)
							if getDistanceBetweenCoords3d(mx, my, mz, x, y, z) <= 5 then
								sampSendChat('/fractionrp ' .. id)
								wait(1000)
							end
						end
					end
				end
			end)
		end)
	end
	sampRegisterChatCommand("stop", function()
		if MODULE.Binder.state.isActive then 
			MODULE.Binder.state.isStop = true
			MODULE.Binder.state.isPause = false
			MODULE.CommandPause.Window[0] = false
			MODULE.MedCard.Window[0] = false
			MODULE.Recept.Window[0] = false
			MODULE.Antibiotik.Window[0] = false
			MODULE.GiveRank.Window[0] = false
		else 
			msg('В данный момент нет активных команд или RP-отыгровок.')
		end
	end)
	sampRegisterChatCommand("fixsize", function()
		settings.ui.dpi = 1.0
		settings.ui.auto_dpi = false
		save_settings()
		msg('Размер интерфейса хелпера сброшен до стандартного значения. Выполняю перезапуск...')
		reload_script = true
		thisScript():reload()
	end)
	sampRegisterChatCommand("pnv", function()
		MODULE.NightVision = not MODULE.NightVision
		setNightVision(MODULE.NightVision)
		MODULE.InfraredVision = false
		setInfraredVision(MODULE.InfraredVision)
		if MODULE.NightVision then
			sampSendChat('/me достаёт из кармана прибор ночного видения и надевает его')
		else
			sampSendChat('/me снимает прибор ночного видения и убирает его в карман')
		end
	end)
	sampRegisterChatCommand("irv", function()
		MODULE.InfraredVision = not MODULE.InfraredVision
		setInfraredVision(MODULE.InfraredVision)
		MODULE.NightVision = false
		setNightVision(MODULE.NightVision)
		if MODULE.InfraredVision then
			sampSendChat('/me достаёт из кармана инфракрасный визор и надевает его')
		else
			sampSendChat('/me снимает инфракрасный визор и убирает его в карман')
		end
	end)
	sampRegisterChatCommand("cruise", function()
		local server = tonumber(getServerNumber())
		if server == 0 or server < 200 then
			if can_run_binder_command() then
				if MODULE.CruiseControl.active then
					MODULE.CruiseControl.active = false
					if isCharInAnyCar(PLAYER_PED) then taskWarpCharIntoCarAsDriver(PLAYER_PED, storeCarCharIsInNoSave(PLAYER_PED)) end
					msg('Круиз-контроль отключён!')
				else
					if not isCharInAnyCar(PLAYER_PED) then
						msg('Вы должны находиться в транспортном средстве!')
						return
					end
					local car = storeCarCharIsInNoSave(PLAYER_PED)
					if not isCarEngineOn(car) then
						msg('Заведите двигатель вашего транспортного средства!')
						return
					end
					local driver = getDriverOfCar(car)
					if driver ~= PLAYER_PED then
						msg('Вы должны быть водителем транспортного средства!')
						return
					end
					local bool, x, y, z = getTargetBlipCoordinates()
					if bool then
						msg('Удалите свою старую метку с карты!')
						return
					end
					MODULE.CruiseControl.point = {x = 0, y = 0, z = 0}
					MODULE.CruiseControl.wait_point = true
					msg('Выберите пункт назначения, поставив метку на карте')
				end
			end
		else
			msg('Данная функция поддерживается только на карте GTA San Andreas. Карты CRMP и Vice City не поддерживаются.')
			play_sound()
		end
	end)
	sampRegisterChatCommand('tab', function() 
		MODULE.Scoreboard.Window[0] = not MODULE.Scoreboard.Window[0] 
	end)
	if not IS_LAUNCHER_EDITION then
		sampRegisterChatCommand("activate", function()
			msg('К сожалению нельзя прямо из игры перейти на VIP версию!')
			msg('Перейдите в личный кабинет https://mtgmods.com/dashboard, и активируйте ключ')
			msg('После активации ключика, скачайте из него платный хелпер')
		end)
	end
	sampRegisterChatCommand("debug", function()
		MODULE.DEBUG = not MODULE.DEBUG 
		msg('Отслеживание серверных данных ' .. (MODULE.DEBUG and 'включено.' or 'выключено.'))
	end)
	if not isMode('none') then
		sampRegisterChatCommand("mb", function(arg)
			if can_run_binder_command() then
				if MODULE.Members.Window[0] then
					MODULE.Members.Window[0] = false
					MODULE.Members.info.check = false
					MODULE.Members.info.open_pending = false
					MODULE.Members.upd.check = false
					msg('Меню списка сотрудников закрыто!')
				else
					MODULE.Members.new = {}
					MODULE.Members.info.open_pending = true
					MODULE.Members.info.check = true
					MODULE.Members.upd.last_time = os.time()
					MODULE.Members.upd.check = true
					sampSendChat("/members")
				end
			end
		end)
	end
	if isMode('mafia') then
		sampRegisterChatCommand('finka', function()
			if not settings.mafia.finkovozka.enable then return end
			MODULE.Finkovoz.Window[0] = not MODULE.Finkovoz.Window[0]
			if MODULE.Finkovoz.Window[0] then
				MODULE.Finkovoz.catalog = nil
				MODULE.Finkovoz.scan_requested = true
			end
		end)
	end
	if not isMode('ghetto') or isMode('mafia') then
		sampRegisterChatCommand("dep", function(arg)
			if can_run_binder_command() then MODULE.Departament.Window[0] = not MODULE.Departament.Window[0] end
		end)
		sampRegisterChatCommand("sob", function(arg)
			if can_run_binder_command() then
				if isParamSampID(arg) then
					MODULE.Sobes.player_id = tonumber(arg)
					MODULE.Sobes.Window[0] = not MODULE.Sobes.Window[0]
				else
					msg('Используйте ' .. message_color_hex .. '/sob [ID игрока]')
					play_sound()
				end	
			end
		end)
	end
	if isMode('police') or isMode('fbi') then
		sampRegisterChatCommand("sum", function(arg)
			if can_run_binder_command() then
				if isParamSampID(arg) then
					if #modules.smart_uk.data ~= 0 then
						MODULE.SumMenu.player_id = tonumber(arg)
						MODULE.SumMenu.Window[0] = true
					else
						msg('Сначала загрузите/заполните систему умного розыска в ' .. message_color_hex .. '/helper - Ассистент')
						play_sound()
					end
				else
					msg('Используйте ' .. message_color_hex .. '/sum [ID игрока]')
					play_sound()
				end	
			end
		end)
		sampRegisterChatCommand("tsm", function(arg)
			if can_run_binder_command() then
				if isParamSampID(arg) then
					if #modules.smart_pdd.data ~= 0 then
						MODULE.TsmMenu.player_id = tonumber(arg)
						MODULE.TsmMenu.Window[0] = true
					else
						msg('Сначала загрузите/заполните систему умных штрафов в ' .. message_color_hex .. '/helper - Ассистент')
						play_sound()
					end
				else
					msg('Используйте ' .. message_color_hex .. '/tsm [ID игрока]')
					play_sound()
				end
			end
		end)
		sampRegisterChatCommand("afind", function(arg)
				send_no_vip_msg()
		end)
		sampRegisterChatCommand("wanted", function(arg)
			sampSendChat('/wanted ' .. arg)
			msg('Рекомендуется использовать команду ' .. message_color_hex .. '/wanteds {ffffff}для автоматического сканирования всего списка розыска.')
		end)
		sampRegisterChatCommand("wanteds", function(arg)
			if MODULE.Wanted.is_update_process and not MODULE.Wanted.Window[0] and not MODULE.Wanted.open_pending then
				MODULE.Wanted.Window[0] = true
				MODULE.Wanted.checker = true
				msg('Меню списка преступников открыто; обновление продолжается.')
			elseif MODULE.Wanted.Window[0] or MODULE.Wanted.updwanteds.stop or MODULE.Wanted.checker or MODULE.Wanted.is_update_process then
				MODULE.Wanted.Window[0] = false
				MODULE.Wanted.checker = false
				MODULE.Wanted.updwanteds.stop = false
				MODULE.Wanted.open_pending = false
				MODULE.Wanted.updwanteds.check = false
				msg('Меню списка преступников закрыто!')
			elseif not MODULE.Wanted.checker then
				MODULE.Wanted.is_update_process = true
				lua_thread.create(function()
					local max_lvl = isMode('fbi') and 7 or 6
					msg('Сканирование /wanted, ожидайте ' .. message_color_hex .. max_lvl .. ' {ffffff}секунд...')
					show_notify('info', 'Arizona Helper', "Сканирование /wanted...", 2500)
					MODULE.Wanted.new = {}
					MODULE.Wanted.open_pending = true
					MODULE.Wanted.checker = true
					for i = max_lvl, 1, -1 do
						if not MODULE.Wanted.open_pending and not MODULE.Wanted.Window[0] then break end
						printStringNow("CHECK WANTED " .. i, 1000)
						sampSendChat('/wanted ' .. i)
						wait(1000)
					end
					MODULE.Wanted.checker = false
					if #MODULE.Wanted.new == 0 then
						MODULE.Wanted.Window[0] = false
						MODULE.Wanted.all = MODULE.Wanted.new
						MODULE.Wanted.open_pending = false
						msg('Сейчас на сервере нет игроков в розыске!')
					else
						msg('Сканирование списка /wanted окончено! Найдено преступников: ' .. message_color_hex .. #MODULE.Wanted.new)
						MODULE.Wanted.all = MODULE.Wanted.new
						local should_open = MODULE.Wanted.open_pending or MODULE.Wanted.Window[0]
						MODULE.Wanted.open_pending = false
						MODULE.Wanted.updwanteds.stop = false
						MODULE.Wanted.updwanteds.time = 0
						MODULE.Wanted.updwanteds.last_time = os.time()
						MODULE.Wanted.updwanteds.check = true
						if should_open then MODULE.Wanted.Window[0] = true end
					end
					MODULE.Wanted.is_update_process = false
				end)
			else
				msg('Дождитесь завершения сканирования!')
				play_sound()
			end
		end)
		sampRegisterChatCommand("patrool", function(arg)
			if MODULE.Post.Window[0] or MODULE.Post.active then
				msg('Чтобы начать патрулирование, сначала освободите пост!')
			else
				MODULE.Patrool.Window[0] = not MODULE.Patrool.Window[0]
			end
		end)
	end
	if not (isMode('ghetto') or isMode('mafia') or isMode('judge')) then
		sampRegisterChatCommand("post", function(arg)
			if MODULE.Patrool.Window[0] or MODULE.Patrool.active then
				msg('Чтобы занять пост, сначала завершите патрулирование!')
			else
				MODULE.Post.Window[0] = not MODULE.Post.Window[0]
			end
		end)
	end
	if isMode('prison') then
		sampRegisterChatCommand("pum", function(arg)
			if can_run_binder_command() then
				if isParamSampID(arg) then
					if #modules.smart_rptp.data ~= 0 then
						MODULE.PumMenu.player_id = tonumber(arg)
						MODULE.PumMenu.Window[0] = true
					else
						msg('Сначала загрузите/заполните систему умного срока в ' .. message_color_hex .. '/helper - Ассистент')
						play_sound()
					end
				else
					msg('Используйте ' .. message_color_hex .. '/pum [ID игрока]')
					play_sound()
				end	
			end
		end)
	end
	if isMode('gov') then
		sampRegisterChatCommand('zeks', function()
			if settings.gov.custom_zeks then
				if MODULE.Zeks.Window[0] or MODULE.Zeks.updzeks.stop then
					MODULE.Zeks.Window[0] = false
					MODULE.Zeks.checker = false
					MODULE.Zeks.updzeks.stop = false
					MODULE.Zeks.open_pending = false
					MODULE.Zeks.updzeks.check = false
					msg('Меню списка заключенных закрыто!')
				elseif not MODULE.Zeks.checker then
					msg('Сканирование /zeks...')
					show_notify('info', 'Arizona Helper', "Сканирование /zeks...", 2500)
					MODULE.Zeks.new = {}
					MODULE.Zeks.open_pending = true
					MODULE.Zeks.checker = true
					sampSendChat('/zeks')
				else
					msg('Дождитесь завершения сканирования!')
					play_sound()
				end
			else
				msg('Вы можете включить улучшенное меню /zeks в ' .. message_color_hex .. '/helper - Ассистент')
				sampSendChat('/zeks')
			end
		end)
	end
	for _, command in ipairs(modules.commands.data.personal) do
		if command.enable then register_command(command.cmd, command.arg, command.text, tonumber(command.waiting), command) end
	end
	for _, command in ipairs(modules.commands.data.fraction.my) do
		if command.enable then register_command(command.cmd, command.arg, command.text, tonumber(command.waiting), command) end
	end
	if modules.player.data.fraction_rank_number >= 9 then
		if not isMode('none') then
			sampRegisterChatCommand('premium', function()
				local premium = MODULE.Premium
				if premium.sending or modules.player.data.fraction_rank_number < 9 or isMode('none') then return end
				sampProcessChatInput('/mb')
				premium.open_pending = MODULE.Members.info.open_pending
			end)
		end
		sampRegisterChatCommand("lm", show_leader_fast_menu)
		sampRegisterChatCommand('fcleaner', function (arg)
			local days = type(arg) == 'string' and arg:match('^(%d+)$')
			days = days and tonumber(days)
			if not days or days < 1 or days >= math.huge then
				msg('Используйте ' .. message_color_hex .. '/fcleaner [кол-во дней афк для кика]')
				return
			end
			local cleaner = MODULE.LeadTools.cleaner
			if cleaner.uninvite or cleaner.awaiting_confirmation or cleaner.confirmation_timed_out then
				msg('Дождитесь завершения предыдущего увольнения перед повторным запуском /fcleaner.')
				return
			end
			cleaner.players_to_kick = {}
			cleaner.day_afk = days
			cleaner.reason_day = 0
			cleaner.awaiting_page = false
			cleaner.uninvite = true
			sampSendChat('/lmenu')
		end)
		for _, command in ipairs(modules.commands.data.fraction_manage.my) do
			if command.enable then register_command(command.cmd, command.arg, command.text, tonumber(command.waiting), command) end
		end
	end
end
local cyrilic_characters = {
    [168] = 'Ё', [184] = 'ё', [192] = 'А', [193] = 'Б', [194] = 'В', [195] = 'Г', [196] = 'Д',
	[197] = 'Е', [198] = 'Ж', [199] = 'З', [200] = 'И', [201] = 'Й', [202] = 'К', [203] = 'Л',
	[204] = 'М', [205] = 'Н', [206] = 'О', [207] = 'П', [208] = 'Р', [209] = 'С', [210] = 'Т',
	[211] = 'У', [212] = 'Ф', [213] = 'Х', [214] = 'Ц', [215] = 'Ч', [216] = 'Ш', [217] = 'Щ',
	[218] = 'Ъ', [219] = 'Ы', [220] = 'Ь', [221] = 'Э', [222] = 'Ю', [223] = 'Я', [224] = 'а',
	[225] = 'б', [226] = 'в', [227] = 'г', [228] = 'д', [229] = 'е', [230] = 'ж', [231] = 'з',
	[232] = 'и', [233] = 'й', [234] = 'к', [235] = 'л', [236] = 'м', [237] = 'н', [238] = 'о',
	[239] = 'п', [240] = 'р', [241] = 'с', [242] = 'т', [243] = 'у', [244] = 'ф', [245] = 'х',
	[246] = 'ц', [247] = 'ч', [248] = 'ш', [249] = 'щ', [250] = 'ъ', [251] = 'ы', [252] = 'ь',
	[253] = 'э', [254] = 'ю', [255] = 'я',
}
function string.rlower(s)
    s = s:lower()
    local strlen = s:len()
    if strlen == 0 then return s end
    s = s:lower()
    local output = ''
    for i = 1, strlen do
        local ch = s:byte(i)
        if ch >= 192 and ch <= 223 then -- upper cyrilic characters
            output = output .. cyrilic_characters[ch + 32]
        elseif ch == 168 then -- Ё
            output = output .. cyrilic_characters[184]
        else
            output = output .. string.char(ch)
        end
    end
    return output
end
function string.rupper(s)
    s = s:upper()
    local strlen = s:len()
    if strlen == 0 then return s end
    s = s:upper()
    local output = ''
    for i = 1, strlen do
        local ch = s:byte(i)
        if ch >= 224 and ch <= 255 then -- lower cyrilic characters
            output = output .. cyrilic_characters[ch - 32]
        elseif ch == 184 then -- ё
            output = output .. cyrilic_characters[168]
        else
            output = output .. string.char(ch)
        end
    end
    return output
end
function translate(name)
	if name and name:match('%a+') then
		name = name:gsub("^%[%d+%]", "")
		local translit_table = {
       		['ph'] = 'ф',['Ph'] = 'Ф',['Ch'] = 'Ч',['ch'] = 'ч',['Th'] = 'Т', ['liy'] = 'лий', 
			['th'] = 'т',['Sh'] = 'Ш',['sh'] = 'ш',['Ae'] = 'Э',['ae'] = 'э', ['ame'] = 'ейм',
			['size'] = 'сайз', ['Jj'] = 'Джейджей',['Whi'] = 'Вай',['lack'] = 'лэк', ['ane'] = 'ейн',
			['whi'] = 'вай',['Ck'] = 'К',['ck'] = 'к',['Kh'] = 'Х',['kh'] = 'х', ['Alexei'] = 'Алексей', 
			['hn'] = 'н',['Hen'] = 'Ген',['Zh'] = 'Ж',['zh'] = 'ж',['Yu'] = 'Ю', ['Jason'] = 'Джейсон',
			['yu'] = 'ю',['Yo'] = 'Ё',['yo'] = 'ё',['Cz'] = 'Ц',['cz'] = 'ц', ['Babe'] = 'Бэйби', 
			['ia'] = 'я', ['ea'] = 'и',['Ya'] = 'Я', ['ya'] = 'я', ['ove'] = 'ав',['ci'] = 'ци',
			['ay'] = 'эй', ['rise'] = 'райз',['oo'] = 'у', ['Oo'] = 'У', ['rown'] = 'раун',
			['Ee'] = 'И', ['ee'] = 'и', ['Un'] = 'Ан', ['un'] = 'ан', ['Ci'] = 'Ци',
			['yse'] = 'уз', ['cate'] = 'кейт', ['eow'] = 'яу', ['yev'] = 'уев', ['Alex'] = 'Алекс',
		}
		for k, v in pairs(translit_table) do name = name:gsub(k, v) end
		local char_table = {
			['B'] = 'Б',['Z'] = 'З',['T'] = 'Т',['Y'] = 'Й',['P'] = 'П',['J'] = 'Дж',['X'] = 'Кс',['G'] = 'Г',
			['V'] = 'В',['H'] = 'Х',['N'] = 'Н',['E'] = 'Е',['I'] = 'И',['D'] = 'Д',['O'] = 'О',['K'] = 'К',['F'] = 'Ф',
			['y`'] = 'ы',['e`'] = 'э',['A'] = 'А',['C'] = 'К',['L'] = 'Л',['M'] = 'М',['W'] = 'В',['Q'] = 'К',
			['U'] = 'А',['R'] = 'Р',['S'] = 'С',['zm'] = 'зьм',['h'] = 'х',['q'] = 'к',['y'] = 'и',['a'] = 'а',
			['w'] = 'в',['b'] = 'б',['v'] = 'в',['g'] = 'г',['d'] = 'д',['e'] = 'е',['z'] = 'з',['i'] = 'и',
			['j'] = 'ж',['k'] = 'к',['l'] = 'л',['m'] = 'м',['n'] = 'н',['o'] = 'о',['p'] = 'п',['r'] = 'р',
			['s'] = 'с',['t'] = 'т',['u'] = 'у',['f'] = 'ф',['x'] = 'x',['c'] = 'к',['``'] = 'ъ',['`'] = 'ь',['_'] = ' '
		}
        for k, v in pairs(char_table) do name = name:gsub(k, v) end
        return name
    end
	return name
end
function isParamSampID(id)
	id = tonumber(id) or nil
	if not id or id < 0 or id > 999 or id % 1 ~= 0 then return false end
	if id == MODULE.Binder.tag.my_id() then return true end
	return sampIsPlayerConnected(id)
end
function play_sound()
	local path_audio = config_dir .. "/Resourse/notify.mp3"
	if doesFileExist(path_audio) then
		local notify_sound = loadAudioStream(path_audio)
		setAudioStreamState(notify_sound, 1)
	end
end

local function get_fastmenu_commands()
	local module = modules.commands
	return getGuiListData(module, module.data.personal, 'fastmenu', function()
		local commands, default_positions = {}, {}
		for _, list in ipairs({module.data.personal, module.data.fraction.my}) do
			for _, command in ipairs(list) do
				if command.arg == '{id}' then
					commands[#commands + 1] = command
					default_positions[command] = #commands
				end
			end
		end
		table.sort(commands, function(a, b)
			local a_order, b_order = tonumber(a.fastmenu_order) or math.huge, tonumber(b.fastmenu_order) or math.huge
			if a_order == b_order then return default_positions[a] < default_positions[b] end
			return a_order < b_order
		end)
		return commands
	end)
end

function show_fast_menu(id)
	if isParamSampID(id) then 
		MODULE.FastMenu.player_id = tonumber(id)
		MODULE.FastMenu.Window[0] = true
	else
		if hotkey_ok and settings.binds.fastmenu then
			msg('Используйте ' .. message_color_hex .. '/hm [ID игрока] {ffffff}или наведитесь на игрока через ' .. message_color_hex .. 'ПКМ + ' .. getNameKeysFrom(settings.binds.fastmenu)) 
		else
			msg('Используйте ' .. message_color_hex .. '/hm [ID игрока]')
		end 
		play_sound()
	end 
end
function show_leader_fast_menu(id)
	if isParamSampID(id) then
		MODULE.LeaderFastMenu.player_id = tonumber(id)
		MODULE.LeaderFastMenu.Window[0] = true
	else
		if hotkey_ok and settings.binds.leader_fastmenu then
			msg('Используйте ' .. message_color_hex .. '/lm [ID игрока] {ffffff}или наведитесь на игрока через ' .. message_color_hex .. 'ПКМ + ' .. getNameKeysFrom(settings.binds.leader_fastmenu)) 
		else
			msg('Используйте ' .. message_color_hex .. '/lm [ID игрока]')
		end 
		play_sound()
	end
end
function get_players()
	local myId = MODULE.Binder.tag.my_id()
	local mx, my, mz = getCharCoordinates(PLAYER_PED)
	local playersInRange = {}
	for _, ped in pairs(getAllChars()) do
		local result, id = sampGetPlayerIdByCharHandle(ped)
		if result and id and id ~= myId and id ~= -1 then
			local nick = sampGetPlayerNickname(id)
			if nick and not nick:find('^Player_') and nick ~= modules.player.data.nick then
				local x, y, z = getCharCoordinates(ped)
				if getDistanceBetweenCoords3d(mx, my, mz, x, y, z) <= 8 then table.insert(playersInRange, id) end
			end
		end
	end
	return playersInRange
end
function openLink(link)
	if IS_MOBILE then
		ffi.cdef[[ void _Z12AND_OpenLinkPKc(const char* link); ]]
		ffi.load('GTASA')._Z12AND_OpenLinkPKc(link)
	else
		os.execute("explorer " .. link)
	end
end
local servers = {
	{name = 'Unknown server', number = '00'},
	-- Arizona
	{name = 'Phoenix', number = '01'},
	{name = 'Tucson', number = '02'},
	{name = 'Scottdale', number = '03'},
	{name = 'Chandler', number = '04'},
	{name = 'Brainburg', number = '05'},
	{name = 'SaintRose', number = '06'},
	{name = 'Mesa', number = '07'},
	{name = 'Red Rock', number = '08'},
	{name = 'Yuma', number = '09'},
	{name = 'Surprise', number = '10'},
	{name = 'Prescott', number = '11'},
	{name = 'Glendale', number = '12'},
	{name = 'Kingman', number = '13'},
	{name = 'Winslow', number = '14'},
	{name = 'Payson', number = '15'},
	{name = 'Gilbert', number = '16'},
	{name = 'Show Low', number = '17'},
	{name = 'Casa Grande', number = '18'},
	{name = 'Page', number = '19'},
	{name = 'Sun City', number = '20'},
	{name = 'Queen Creek', number = '21'},
	{name = 'Sedona', number = '22'},
	{name = 'Holiday', number = '23'},
	{name = 'Wednesday', number = '24'},
	{name = 'Yava', number = '25'},
	{name = 'Faraway', number = '26'},
	{name = 'Bumble Bee', number = '27'},
	{name = 'Christmas', number = '28'},
	{name = 'Mirage', number = '29'},
	{name = 'Love', number = '30'},
	{name = 'Drake', number = '31'},
	{name = 'Space', number = '32'},
	{name = 'Home', number = '33'},
	-- Arizona Mobile
	{name = 'Mobile III', number = '103'},
	{name = 'Mobile II', number = '102'},
	{name = 'Mobile I', number = '101'},
	-- Arizona VC
	{name = 'Vice City'	, number = '200'},
	-- Rodina
	{name = 'Центральный округ'	, number = '301'},
	{name = 'Южный округ', number = '302'},
	{name = 'Северный округ', number = '303'},
	{name = 'Восточный округ', number = '304'},
	{name = 'Западный округ', number = '305'},
	{name = 'Приморский округ', number = '306'},
	{name = 'Федеральный округ', number = '307'},
	-- Rodina Mobile
	{name = 'Москва', number = '401'},
	{name = 'Санкт Петербург', number = '402'},
	{name = 'Екатеринбург', number = '403'}
}
function getServerNumber()
	local name = sampGetCurrentServerName():gsub('%-', ' ')
	for _, s in ipairs(servers) do if name:find(s.name) then return s.number end end
	return '00'
end
function getServerName(number)
	for _, s in ipairs(servers) do if tostring(number) == tostring(s.number) then return s.name end end
	return ''
end
function getServerQueue()
	local scoreboard = MODULE.Scoreboard
	
	local now = os.time()
	if scoreboard.queue_loading or now - scoreboard.queue_last_request < 1 then return end
	scoreboard.queue_loading = true
	scoreboard.queue_last_request = now

	local server = tonumber(getServerNumber())
	if scoreboard.queue_server ~= server then
		scoreboard.queue_server = server
		scoreboard.queue = 0
		scoreboard.queue_last_request = 0
	end

	local group, number
	if server > 0 and server < 100 then
		group, number = 'arizona', server
	elseif server > 100 and server < 200 then
		group, number = 'arizonaMobile', server - 100
	elseif server == 200 then
		group, number = 'vc', 1
	elseif server > 300 and server < 400 then
		group, number = 'rodina', server - 300
	elseif server > 400 and server < 500 then
		group, number = 'rodinaMobile', server - 400
	else
		return
	end

	asyncHttpRequest('GET', 'https://api.arizona-five.com/launcher/servers', {timeout = 1},
		function(response)
			scoreboard.queue_loading = false
			if tonumber(getServerNumber()) ~= server or response.status_code ~= 200 then return end
			local ok, data = pcall(decodeJson, response.text or '')
			if not ok or type(data) ~= 'table' or type(data[group]) ~= 'table' then return end

			local queue = 0
			for _, entry in pairs(data[group]) do
				if type(entry) == 'table' and tonumber(entry.number) == number then
					queue = tonumber(entry.queue) or 0
					break
				end
			end
			scoreboard.queue = math.max(0, math.floor(queue))
		end,
		function()
			scoreboard.queue_loading = false
		end
	)
end
function sampGetPlayerIdByNickname(nick)
	if type(nick) ~= 'string' or nick == '' then return -1 end
	local myid = MODULE.Binder.tag.my_id()
	if IS_MOBILE then
		if nick == modules.player.data.nick then return myid end
	else
		if sampGetPlayerNickname(myid) == nick then return myid end
	end
	for i = 0, 999 do
	    if sampIsPlayerConnected(i) and sampGetPlayerNickname(i) == nick then return i end
	end
	return -1
end
local car_colors = {
	[0] = "чёрного", [1] = "белого", [2] = "бирюзового", [3] = "бордового", [4] = "хвойного", [5] = "пурпурного", [6] = "жёлтого", [7] = "голубого", [8] = "серого", 
	[9] = "оливкового", [10] = "синего", [11] = "серого", [12] = "голубого", [13] = "графитового", [14] = "светлого", [15] = "светлого", [16] = "хвойного", [17] = "бордового", 
	[18] = "бордового", [19] = "серого", [20] = "синего", [21] = "бордового", [22] = "бордового", [23] = "серого", [24] = "графитового", [25] = "серого", [26] = "светлого", 
	[27] = "тусклого", [28] = "синего", [29] = "светлого", [30] = "бордового", [31] = "бордового", [32] = "голубоватого", [33] = "серого", [34] = "тусклого", 
	[35] = "коричневого", [36] = "синего", [37] = "хвойного", [38] = "серого", [39] = "синего", [40] = "тёмного", [41] = "коричневого", [42] = "коричневого",
	[43] = "бордового", [44] = "хвойного", [45] = "бордового", [46] = "бежевого", [47] = "оливкового", [48] = "оливкового", [49] = "серого", [50] = "серебристого", 
	[51] = "хвойного", [52] = "синего", [53] = "синего", [54] = "синего", [55] = "коричневого", [56] = "голубого", [57] = "оливкового", [58] = "тёмно-красного",
	[59] = "синего", [60] = "светлого", [61] = "оранжевого", [62] = "тёмно-красного", [63] = "серебристого", [64] = "светлого", [65] = "оливкового", [66] = "коричневого",
	[67] = "асфальтового", [68] = "оливкового", [69] = "кварцевого", [70] = "тёмно-красного", [71] = "светлого", [72] = "тёмно-серого", [73] = "оливкового", [74] = "бордового",
	[75] = "синего", [76] = "оливкового", [77] = "оранжевого", [78] = "бордового", [79] = "синего", [80] = "розового", [81] = "оливкового", [82] = "тёмно-красного",
	[83] = "бирюзового", [84] = "коричневого", [85] = "розового", [86] = "хвойного", [87] = "синего", [88] = "винного", [89] = "оливкового", [90] = "светлого", 
	[91] = "тёмно-синего", [92] = "тёмно-серого", [93] = "голубоватого", [94] = "синего", [95] = "синего", [96] = "светлого", [97] = "асфальтового", [98] = "голубоватого",
	[99] = "коричневого", [100] = "бриллиантового", [101] = "кобальтового", [102] = "коричневого", [103] = "синего", [104] = "коричневого", [105] = "серого", [106] = "синего", 
	[107] = "оливкового", [108] = "бриллиантового", [109] = "серого", [110] = "оливкового", [111] = "серого", [112] = "серого", [113] = "коричневого", [114] = "зелёного", 
	[115] = "тёмно-красного", [116] = "синего", [117] = "бордового", [118] = "голубого", [119] = "коричневого", [120] = "оливкового", [121] = "бордового", [122] = "тёмно-серого",
	[123] = "коричневого", [124] = "тёмно-красного", [125] = "синего", [126] = "розового", [127] = "чёрного", [128] = "зелёного", [129] = "бордового", [130] = "синего",
	[131] = "коричневого", [132] = "тёмно-красного", [133] = "чёрного", [134] = "фиолетового", [135] = "ярко-синего", [136] = "аметистового", [137] = "зелёного", [138] = "серого",
	[139] = "пурпурного", [140] = "светлого", [141] = "тёмно-серого", [142] = "оливкового", [143] = "фиолетового", [144] = "фиолетового", [145] = "зелёного", [146] = "пурпурного",
	[147] = "фиолетового", [148] = "оливкового", [149] = "тёмного", [150] = "тёмно-зелёного", [151] = "зеленого", [152] = "синего", [153] = "зелёного", [154] = "салатового",
	[155] = "бирюзового", [156] = "коричневого", [157] = "светлого", [158] = "оранжевого", [159] = "коричневого", [160] = "тёмно-зелёного", [161] = "винного", [162] = "синего",
	[163] = "графитового", [164] = "чёрного", [165] = "бирюзового", [166] = "бирюзового", [167] = "фиолетового", [168] = "бордового", [169] = "фиолетового", [170] = "фиолетового", 
	[171] = "фиолетового", [172] = "хвойного", [173] = "коричневого", [174] = "коричневого", [175] = "коричневого", [176] = "пурпурного", [177] = "пурпурного", [178] = "пурпурного", 
	[179] = "фиолетового", [180] = "коричневого", [181] = "красного", [182] = "оранжевого", [183] = "оливкового", [184] = "голубого", [185] = "чёрного", [186] = "чёрного", 
	[187] = "зелёного", [188] = "зелёного", [189] = "зелёного", [190] = "пурпурного", [191] = "салатового", [192] = "светлого", [193] = "светлого", [194] = "оливкового", 
	[195] = "оливкового", [196] = "серого", [197] = "оливкового", [198] = "синего", [199] = "оливкового", [200] = "странного", [201] = "синего", [202] = "зелёного", [203] = "синего",
	[204] = "голубого", [205] = "синего", [206] = "тёмно-синего", [207] = "голубого", [208] = "синего", [209] = "синего", [210] = "синего", [211] = "фиолетового",
	[212] = "оранжевого", [213] = "светлого", [214] = "оливкового", [215] = "чёрного", [216] = "оранжевого", [217] = "бирюзового", [218] = "бледно-розового", [219] = "оранжевого", 
	[220] = "розового", [221] = "оливкового", [222] = "оранжевого", [223] = "синего", [224] = "бордового", [225] = "хвойного", [226] = "салатового", [227] = "зелёного", 
	[228] = "бледного", [229] = "салатового", [230] = "бордового", [231] = "коричневого", [232] = "розового", [233] = "пурпурного", [234] = "тёмно-зелёного", [235] = "оливкового",
	[236] = "хвойного", [237] = "пурпурного", [238] = "оранжевого", [239] = "коричневого", [240] = "голубого", [241] = "зеленого", [242] = "фиолетового", [243] = "зелёного", 
	[244] = "коричневого", [245] = "хвойного", [246] = "голубого", [247] = "синего", [248] = "бордового", [249] = "бордового", [250] = "серого", [251] = "серого", [252] = "чёрного", 
	[253] = "серого", [254] = "коричневого", [255] = "синего"
}
local function download_vehicles()
	local server_file = tonumber(getServerNumber()) > 300 and 'VehiclesRodina.json' or 'Vehicles.json'
	download_file = 'vehicles'
	downloadFileFromUrlToPath('https://mtgmods.github.io/arizona-helper/SmartVEH/' .. server_file, modules.vehicles.path)
end

function get_vehicle_name(id)
	local map = modules.vehicles.byId
	if map and map[id] then return map[id] end
	msg('Не удалось получить модель т/с ' .. id .. " ID, обновляю конфиг транспорта...")
	download_vehicles()
	return 'транспортного средства'
end
function get_near_car(only_with_driver, return_id)
	local closest_car, closest_id
	local closest_distance = 50
	local my_pos = {getCharCoordinates(PLAYER_PED)}
	local my_car = nil

	if isCharInAnyCar(PLAYER_PED) then my_car = storeCarCharIsInNoSave(PLAYER_PED) end

	for _, vehicle in ipairs(getAllVehicles()) do
		if vehicle ~= my_car then
			if (not only_with_driver) or doesCharExist(getDriverOfCar(vehicle)) then
				local vehicle_pos = {getCarCoordinates(vehicle)}
				local distance = getDistanceBetweenCoords3d(my_pos[1], my_pos[2], my_pos[3], vehicle_pos[1], vehicle_pos[2], vehicle_pos[3])
				if distance < closest_distance then
					local found, vehicle_id = true, nil
					if return_id then found, vehicle_id = sampGetVehicleIdByCarHandle(vehicle) end
					if found then closest_car, closest_distance, closest_id = vehicle, distance, vehicle_id end
				end
			end
		end
	end

	if return_id then return closest_id end
	if not closest_car then return 'транспортного средства' end

	local clr1 = getCarColours(closest_car)
	local CarColorName = clr1 and (' ' .. car_colors[clr1] .. ' цвета') or ''
	
	local plateText = ''
	for _, plate in pairs(modules.vehicles.cache) do
		local result, veh = sampGetCarHandleBySampVehicleId(plate.carID)
		if result and veh == closest_car then
			plateText = ' с номерами ' .. plate.number
			break
		end
	end

	return (get_vehicle_name(getCarModel(closest_car)) .. CarColorName .. plateText)
end
function initialize_vehicles()
	modules.vehicles.byId = {}
	for _, v in ipairs(modules.vehicles.data) do if v.model_id then modules.vehicles.byId[v.model_id] = v.name end end
end
local streets = {
	{"Гольф-клуб Ависпа", -2667.810, -302.135, -28.831, -2646.400, -262.320, 71.169},
	{"Аэропорт СФ", -1315.420, -405.388, 15.406, -1264.400, -209.543, 25.406},
	{"Гольф-клуб Ависпа", -2550.040, -355.493, 0.000, -2470.040, -318.493, 39.700},
	{"Аэропорт СФ", -1490.330, -209.543, 15.406, -1264.400, -148.388, 25.406},
	{"Гарсия", -2395.140, -222.589, -5.3, -2354.090, -204.792, 200.000},
	{"Тенистые ручьи", -1632.830, -2263.440, -3.0, -1601.330, -2231.790, 200.000},
	{"Восточный ЛС", 2381.680, -1494.030, -89.084, 2421.030, -1454.350, 110.916},
	{"Грузовой склад ЛВ", 1236.630, 1163.410, -89.084, 1277.050, 1203.280, 110.916},
	{"Блэкфилдский перекрёсток", 1277.050, 1044.690, -89.084, 1315.350, 1087.630, 110.916},
	{"Гольф-клуб Ависпа", -2470.040, -355.493, 0.000, -2270.040, -318.493, 46.100},
	{"Темпл драйв", 1252.330, -926.999, -89.084, 1357.000, -910.170, 110.916},
	{"Вокзал ЛС", 1692.620, -1971.800, -20.492, 1812.620, -1932.800, 79.508},
	{"Грузовой склад ЛВ", 1315.350, 1044.690, -89.084, 1375.600, 1087.630, 110.916},
	{"Лос-Флорес", 2581.730, -1454.350, -89.084, 2632.830, -1393.420, 110.916},
	{"Азартный район", 2437.390, 1858.100, -39.084, 2495.090, 1970.850, 60.916},
	{"Истербэйский химзавод", -1132.820, -787.391, 0.000, -956.476, -768.027, 200.000},
	{"Центральный район СФ", 1370.850, -1170.870, -89.084, 1463.900, -1130.850, 110.916},
	{"Восточная Эспаланда", -1620.300, 1176.520, -4.5, -1580.010, 1274.260, 200.000},
	{"Станция Маркет", 787.461, -1410.930, -34.126, 866.009, -1310.210, 65.874},
	{"Вокзал ЛВ", 2811.250, 1229.590, -39.594, 2861.250, 1407.590, 60.406},
	{"Перекрёсток Монтгомери", 1582.440, 347.457, 0.000, 1664.620, 401.750, 200.000},
	{"Мост Фредерик", 2759.250, 296.501, 0.000, 2774.250, 594.757, 200.000},
	{"Станция Йеллоу-Белл", 1377.480, 2600.430, -21.926, 1492.450, 2687.360, 78.074},
	{"Центральный район СФ", 1507.510, -1385.210, 110.916, 1582.550, -1325.310, 335.916},
	{"Отель Ночные волки", 2185.330, -1210.740, -89.084, 2281.450, -1154.590, 110.916},
	{"Гора Вайнвуд", 1318.130, -910.170, -89.084, 1357.000, -768.027, 110.916},
	{"Гольф-клуб Ависпа", -2361.510, -417.199, 0.000, -2270.040, -355.493, 200.000},
	{"Больница Джефферсон", 1996.910, -1449.670, -89.084, 2056.860, -1350.720, 110.916},
	{"Западаное шоссе", 1236.630, 2142.860, -89.084, 1297.470, 2243.230, 110.916},
	{"Джефферсон", 2124.660, -1494.030, -89.084, 2266.210, -1449.670, 110.916},
	{"Северное шоссе ЛВ", 1848.400, 2478.490, -89.084, 1938.800, 2553.490, 110.916},
	{"Родео драйв", 422.680, -1570.200, -89.084, 466.223, -1406.050, 110.916},
	{"Вокзал СФ", -2007.830, 56.306, 0.000, -1922.000, 224.782, 100.000},
	{"Центральный район СФ", 1391.050, -1026.330, -89.084, 1463.900, -926.999, 110.916},
	{"Западный Редсандс", 1704.590, 2243.230, -89.084, 1777.390, 2342.830, 110.916},
	{"Маленькая Мексика", 1758.900, -1722.260, -89.084, 1812.620, -1577.590, 110.916},
	{"Блэкфилдский перекрёсток", 1375.600, 823.228, -89.084, 1457.390, 919.447, 110.916},
	{"Аэропорт ЛС", 1974.630, -2394.330, -39.084, 2089.000, -2256.590, 60.916},
	{"Бекон-Хилл", -399.633, -1075.520, -1.489, -319.033, -977.516, 198.511},
	{"Родео драйв", 334.503, -1501.950, -89.084, 422.680, -1406.050, 110.916},
	{"Гора Вайнвуд", 225.165, -1369.620, -89.084, 334.503, -1292.070, 110.916},
	{"Центральный район СФ", 1724.760, -1250.900, -89.084, 1812.620, -1150.870, 110.916},
	{"Стрип", 2027.400, 1703.230, -89.084, 2137.400, 1783.230, 110.916},
	{"Центральный район СФ", 1378.330, -1130.850, -89.084, 1463.900, -1026.330, 110.916},
	{"Блэкфилдский перекрёсток", 1197.390, 1044.690, -89.084, 1277.050, 1163.390, 110.916},
	{"Автовокзал", 1073.220, -1842.270, -89.084, 1323.900, -1804.210, 110.916},
	{"Монтгомери", 1451.400, 347.457, -6.1, 1582.440, 420.802, 200.000},
	{"Фостерская долина", -2270.040, -430.276, -1.2, -2178.690, -324.114, 200.000},
	{"Блэкфилд", 1325.600, 596.349, -89.084, 1375.600, 795.010, 110.916},
	{"Аэропорт ЛС", 2051.630, -2597.260, -39.084, 2152.450, -2394.330, 60.916},
	{"Гора Вайнвуд", 1096.470, -910.170, -89.084, 1169.130, -768.027, 110.916},
	{"Гольф-корт Йеллоубелл", 1457.460, 2723.230, -89.084, 1534.560, 2863.230, 110.916},
	{"Стрип", 2027.400, 1783.230, -89.084, 2162.390, 1863.230, 110.916},
	{"Джефферсон", 2056.860, -1210.740, -89.084, 2185.330, -1126.320, 110.916},
	{"Гора Вайнвуд", 952.604, -937.184, -89.084, 1096.470, -860.619, 110.916},
	{"Эль-Кебрадос", -1372.140, 2498.520, 0.000, -1277.590, 2615.350, 200.000},
	{"Лас-Колинас", 2126.860, -1126.320, -89.084, 2185.330, -934.489, 110.916},
	{"Лас-Колинас", 1994.330, -1100.820, -89.084, 2056.860, -920.815, 110.916},
	{"Гора Вайнвуд", 647.557, -954.662, -89.084, 768.694, -860.619, 110.916},
	{"Грузовой склад ЛВ", 1277.050, 1087.630, -89.084, 1375.600, 1203.280, 110.916},
	{"Северное шоссе ЛВ", 1377.390, 2433.230, -89.084, 1534.560, 2507.230, 110.916},
	{"Уиллоуфилд", 2201.820, -2095.000, -89.084, 2324.000, -1989.900, 110.916},
	{"Северное шоссе ЛВ", 1704.590, 2342.830, -89.084, 1848.400, 2433.230, 110.916},
	{"Темпл драйв", 1252.330, -1130.850, -89.084, 1378.330, -1026.330, 110.916},
	{"Маленькая Мексика", 1701.900, -1842.270, -89.084, 1812.620, -1722.260, 110.916},
	{"Квинс", -2411.220, 373.539, 0.000, -2253.540, 458.411, 200.000},
	{"Аэропорт ЛВ", 1515.810, 1586.400, -12.500, 1729.950, 1714.560, 87.500},
	{"Гора Вайнвуд", 225.165, -1292.070, -89.084, 466.223, -1235.070, 110.916},
	{"Темпл драйв", 1252.330, -1026.330, -89.084, 1391.050, -926.999, 110.916},
	{"Восточный ЛС", 2266.260, -1494.030, -89.084, 2381.680, -1372.040, 110.916},
	{"Восточное шоссе ЛВ", 2623.180, 943.235, -89.084, 2749.900, 1055.960, 110.916},
	{"Уиллоуфилд", 2541.700, -1941.400, -89.084, 2703.580, -1852.870, 110.916},
	{"Лас-Колинас", 2056.860, -1126.320, -89.084, 2126.860, -920.815, 110.916},
	{"Восточное шоссе ЛВ", 2625.160, 2202.760, -89.084, 2685.160, 2442.550, 110.916},
	{"Родео драйв", 225.165, -1501.950, -89.084, 334.503, -1369.620, 110.916},
	{"Пустынный округ", -365.167, 2123.010, -3.0, -208.570, 2217.680, 200.000},
	{"Восточное шоссе ЛВ", 2536.430, 2442.550, -89.084, 2685.160, 2542.550, 110.916},
	{"Родео драйв", 334.503, -1406.050, -89.084, 466.223, -1292.070, 110.916},
	{"Вайнвуд", 647.557, -1227.280, -89.084, 787.461, -1118.280, 110.916},
	{"Родео драйв", 422.680, -1684.650, -89.084, 558.099, -1570.200, 110.916},
	{"Северное шоссе ЛВ", 2498.210, 2542.550, -89.084, 2685.160, 2626.550, 110.916},
	{"Центральный район СФ", 1724.760, -1430.870, -89.084, 1812.620, -1250.900, 110.916},
	{"Родео драйв", 225.165, -1684.650, -89.084, 312.803, -1501.950, 110.916},
	{"Джефферсон", 2056.860, -1449.670, -89.084, 2266.210, -1372.040, 110.916},
	{"Туманный округ", 603.035, 264.312, 0.000, 761.994, 366.572, 200.000},
	{"Темпл драйв", 1096.470, -1130.840, -89.084, 1252.330, -1026.330, 110.916},
	{"Красный ж/д мост", -1087.930, 855.370, -89.084, -961.950, 986.281, 110.916},
	{"Пляж Верона", 1046.150, -1722.260, -89.084, 1161.520, -1577.590, 110.916},
	{"Центральный банк ЛС", 1323.900, -1722.260, -89.084, 1440.900, -1577.590, 110.916},
	{"Гора Вайнвуд", 1357.000, -926.999, -89.084, 1463.900, -768.027, 110.916},
	{"Родео драйв", 466.223, -1570.200, -89.084, 558.099, -1385.070, 110.916},
	{"Гора Вайнвуд", 911.802, -860.619, -89.084, 1096.470, -768.027, 110.916},
	{"Гора Вайнвуд", 768.694, -954.662, -89.084, 952.604, -860.619, 110.916},
	{"Южное шоссе ЛВ", 2377.390, 788.894, -89.084, 2537.390, 897.901, 110.916},
	{"Айдлвуд", 1812.620, -1852.870, -89.084, 1971.660, -1742.310, 110.916},
	{"Порт ЛС", 2089.000, -2394.330, -89.084, 2201.820, -2235.840, 110.916},
	{"Коммерческий район", 1370.850, -1577.590, -89.084, 1463.900, -1384.950, 110.916},
	{"Северное шоссе ЛВ", 2121.400, 2508.230, -89.084, 2237.400, 2663.170, 110.916},
	{"Темпл драйв", 1096.470, -1026.330, -89.084, 1252.330, -910.170, 110.916},
	{"Глен Парк", 1812.620, -1449.670, -89.084, 1996.910, -1350.720, 110.916},
	{"Аэропорт ЛВ", -1242.980, -50.096, 0.000, -1213.910, 578.396, 200.000},
	{"Мост Мартина", -222.179, 293.324, 0.000, -122.126, 476.465, 200.000},
	{"Стрип", 2106.700, 1863.230, -89.084, 2162.390, 2202.760, 110.916},
	{"Уиллоуфилд", 2541.700, -2059.230, -89.084, 2703.580, -1941.400, 110.916},
	{"Канал Марина", 807.922, -1577.590, -89.084, 926.922, -1416.250, 110.916},
	{"Аэропорт ЛВ", 1457.370, 1143.210, -89.084, 1777.400, 1203.280, 110.916},
	{"Айдлвуд", 1812.620, -1742.310, -89.084, 1951.660, -1602.310, 110.916},
	{"Восточная Эспаланда", -1580.010, 1025.980, -6.1, -1499.890, 1274.260, 200.000},
	{"Центральный район СФ", 1370.850, -1384.950, -89.084, 1463.900, -1170.870, 110.916},
	{"Мост Мако", 1664.620, 401.750, 0.000, 1785.140, 567.203, 200.000},
	{"Родео драйв", 312.803, -1684.650, -89.084, 422.680, -1501.950, 110.916},
	{"Площадь Першинг", 1440.900, -1722.260, -89.084, 1583.500, -1577.590, 110.916},
	{"Гора Вайнвуд", 687.802, -860.619, -89.084, 911.802, -768.027, 110.916},
	{"Мост Гант", -2741.070, 1490.470, -6.1, -2616.400, 1659.680, 200.000},
	{"Лас-Колинас", 2185.330, -1154.590, -89.084, 2281.450, -934.489, 110.916},
	{"Гора Вайнвуд", 1169.130, -910.170, -89.084, 1318.130, -768.027, 110.916},
	{"Северное шоссе ЛВ", 1938.800, 2508.230, -89.084, 2121.400, 2624.230, 110.916},
	{"Коммерческий район", 1667.960, -1577.590, -89.084, 1812.620, -1430.870, 110.916},
	{"КПП ЛС-СФ", 72.648, -1544.170, -89.084, 225.165, -1404.970, 110.916},
	{"Рока Эскаланте", 2536.430, 2202.760, -89.084, 2625.160, 2442.550, 110.916},
	{"КПП ЛС-СФ", 72.648, -1684.650, -89.084, 225.165, -1544.170, 110.916},
	{"Центральный Рынок", 952.663, -1310.210, -89.084, 1072.660, -1130.850, 110.916},
	{"Лас-Колинас", 2632.740, -1135.040, -89.084, 2747.740, -945.035, 110.916},
	{"Гора Вайнвуд", 861.085, -674.885, -89.084, 1156.550, -600.896, 110.916},
	{"Кингс", -2253.540, 373.539, -9.1, -1993.280, 458.411, 200.000},
	{"Восточный Редсандс", 1848.400, 2342.830, -89.084, 2011.940, 2478.490, 110.916},
	{"Центральный район СФ", -1580.010, 744.267, -6.1, -1499.890, 1025.980, 200.000},
	{"Автовокзал", 1046.150, -1804.210, -89.084, 1323.900, -1722.260, 110.916},
	{"Гора Вайнвуд", 647.557, -1118.280, -89.084, 787.461, -954.662, 110.916},
	{"Океанское побережье", -2994.490, 277.411, -9.1, -2867.850, 458.411, 200.000},
	{"Грингласский колледж", 964.391, 930.890, -89.084, 1166.530, 1044.690, 110.916},
	{"Глен Парк", 1812.620, -1100.820, -89.084, 1994.330, -973.380, 110.916},
	{"Грузовой склад ЛВ", 1375.600, 919.447, -89.084, 1457.370, 1203.280, 110.916},
	{"Пустынный округ", -405.770, 1712.860, -3.0, -276.719, 1892.750, 200.000},
	{"Пляж Верона", 1161.520, -1722.260, -89.084, 1323.900, -1577.590, 110.916},
	{"Восточный ЛС", 2281.450, -1372.040, -89.084, 2381.680, -1135.040, 110.916},
	{"Дворец Калигулы", 2137.400, 1703.230, -89.084, 2437.390, 1783.230, 110.916},
	{"Айдлвуд", 1951.660, -1742.310, -89.084, 2124.660, -1602.310, 110.916},
	{"Пилигрим", 2624.400, 1383.230, -89.084, 2685.160, 1783.230, 110.916},
	{"Айдлвуд", 2124.660, -1742.310, -89.084, 2222.560, -1494.030, 110.916},
	{"Квинс", -2533.040, 458.411, 0.000, -2329.310, 578.396, 200.000},
	{"Центральный район СФ", -1871.720, 1176.420, -4.5, -1620.300, 1274.260, 200.000},
	{"Коммерческий район", 1583.500, -1722.260, -89.084, 1758.900, -1577.590, 110.916},
	{"Восточный ЛС", 2381.680, -1454.350, -89.084, 2462.130, -1135.040, 110.916},
	{"Канал Марина", 647.712, -1577.590, -89.084, 807.922, -1416.250, 110.916},
	{"Гора Вайнвуд", 72.648, -1404.970, -89.084, 225.165, -1235.070, 110.916},
	{"Вайнвуд", 647.712, -1416.250, -89.084, 787.461, -1227.280, 110.916},
	{"Восточный ЛС", 2222.560, -1628.530, -89.084, 2421.030, -1494.030, 110.916},
	{"Родео драйв", 558.099, -1684.650, -89.084, 647.522, -1384.930, 110.916},
	{"Истерский Тоннель", -1709.710, -833.034, -1.5, -1446.010, -730.118, 200.000},
	{"Родео драйв", 466.223, -1385.070, -89.084, 647.522, -1235.070, 110.916},
	{"Восточный Редсандс", 1817.390, 2202.760, -89.084, 2011.940, 2342.830, 110.916},
	{"Азартный район", 2162.390, 1783.230, -89.084, 2437.390, 1883.230, 110.916},
	{"БК Рифа", 1971.660, -1852.870, -89.084, 2222.560, -1742.310, 110.916},
	{"Перекрёсток Монтгомери", 1546.650, 208.164, 0.000, 1745.830, 347.457, 200.000},
	{"Уиллоуфилд", 2089.000, -2235.840, -89.084, 2201.820, -1989.900, 110.916},
	{"Темпл драйв", 952.663, -1130.840, -89.084, 1096.470, -937.184, 110.916},
	{"Прикл Пайн", 1848.400, 2553.490, -89.084, 1938.800, 2863.230, 110.916},
	{"Аэропорт ЛС", 1400.970, -2669.260, -39.084, 2189.820, -2597.260, 60.916},
	{"Белый мост", -1213.910, 950.022, -89.084, -1087.930, 1178.930, 110.916},
	{"Белый мост", -1339.890, 828.129, -89.084, -1213.910, 1057.040, 110.916},
	{"Красный ж/д мост", -1339.890, 599.218, -89.084, -1213.910, 828.129, 110.916},
	{"Красный ж/д мост", -1213.910, 721.111, -89.084, -1087.930, 950.022, 110.916},
	{"Пляж Верона", 930.221, -2006.780, -89.084, 1073.220, -1804.210, 110.916},
	{"Зелёный утёс", 1073.220, -2006.780, -89.084, 1249.620, -1842.270, 110.916},
	{"Гора Вайнвуд", 787.461, -1130.840, -89.084, 952.604, -954.662, 110.916},
	{"Гора Вайнвуд", 787.461, -1310.210, -89.084, 952.663, -1130.840, 110.916},
	{"Коммерческий район", 1463.900, -1577.590, -89.084, 1667.960, -1430.870, 110.916},
	{"Центральный Рынок", 787.461, -1416.250, -89.084, 1072.660, -1310.210, 110.916},
	{"Западный Рокшор", 2377.390, 596.349, -89.084, 2537.390, 788.894, 110.916},
	{"Северное шоссе ЛВ", 2237.400, 2542.550, -89.084, 2498.210, 2663.170, 110.916},
	{"Восточный пляж ЛС", 2632.830, -1668.130, -89.084, 2747.740, -1393.420, 110.916},
	{"Мост Фаллоу", 434.341, 366.572, 0.000, 603.035, 555.680, 200.000},
	{"Уиллоуфилд", 2089.000, -1989.900, -89.084, 2324.000, -1852.870, 110.916},
	{"Чайнатаун", -2274.170, 578.396, -7.6, -2078.670, 744.170, 200.000},
	{"Скалистый массив ЛВ", -208.570, 2337.180, 0.000, 8.430, 2487.180, 200.000},
	{"БК Ацтеки", 2324.000, -2145.100, -89.084, 2703.580, -2059.230, 110.916},
	{"Истербэйский химзавод", -1132.820, -768.027, 0.000, -956.476, -578.118, 200.000},
	{"Казино Висадж", 1817.390, 1703.230, -89.084, 2027.400, 1863.230, 110.916},
	{"Океанское побережье", -2994.490, -430.276, -1.2, -2831.890, -222.589, 200.000},
	{"Гора Вайнвуд", 321.356, -860.619, -89.084, 687.802, -768.027, 110.916},
	{"Нефтяной комплекс", 176.581, 1305.450, -3.0, 338.658, 1520.720, 200.000},
	{"Гора Вайнвуд", 321.356, -768.027, -89.084, 700.794, -674.885, 110.916},
	{"Пилигрим", 2162.390, 1883.230, -89.084, 2437.390, 2012.180, 110.916},
	{"БК Вагос", 2747.740, -1668.130, -89.084, 2959.350, -1498.620, 110.916},
	{"Джефферсон", 2056.860, -1372.040, -89.084, 2281.450, -1210.740, 110.916},
	{"Центральный район СФ", 1463.900, -1290.870, -89.084, 1724.760, -1150.870, 110.916},
	{"Центральный район СФ", 1463.900, -1430.870, -89.084, 1724.760, -1290.870, 110.916},
	{"Белый мост", -1499.890, 696.442, -179.615, -1339.890, 925.353, 20.385},
	{"Южное шоссе ЛВ", 1457.390, 823.228, -89.084, 2377.390, 863.229, 110.916},
	{"Восточный ЛС", 2421.030, -1628.530, -89.084, 2632.830, -1454.350, 110.916},
	{"Грингласский колледж", 964.391, 1044.690, -89.084, 1197.390, 1203.220, 110.916},
	{"Лас-Колинас", 2747.740, -1120.040, -89.084, 2959.350, -945.035, 110.916},
	{"Гора Вайнвуд", 737.573, -768.027, -89.084, 1142.290, -674.885, 110.916},
	{"Порт ЛС", 2201.820, -2730.880, -89.084, 2324.000, -2418.330, 110.916},
	{"Восточный ЛС", 2462.130, -1454.350, -89.084, 2581.730, -1135.040, 110.916},
	{"Грув", 2222.560, -1722.330, -89.084, 2632.830, -1628.530, 110.916},
	{"Гольф-клуб Ависпа", -2831.890, -430.276, -6.1, -2646.400, -222.589, 200.000},
	{"Уиллоуфилд", 1970.620, -2179.250, -89.084, 2089.000, -1852.870, 110.916},
	{"Северная Эспланада", -1982.320, 1274.260, -4.5, -1524.240, 1358.900, 200.000},
	{"Казино Шулер", 1817.390, 1283.230, -89.084, 2027.390, 1469.230, 110.916},
	{"Порт ЛС", 2201.820, -2418.330, -89.084, 2324.000, -2095.000, 110.916},
	{"Мотель Последний грош", 1823.080, 596.349, -89.084, 1997.220, 823.228, 110.916},
	{"Бэйсайнд-Марина", -2353.170, 2275.790, 0.000, -2153.170, 2475.790, 200.000},
	{"Кингс", -2329.310, 458.411, -7.6, -1993.280, 578.396, 200.000},
	{"Эль-Корона", 1692.620, -2179.250, -89.084, 1812.620, -1842.270, 110.916},
	{"Блэкфилдская часовня", 1375.600, 596.349, -89.084, 1558.090, 823.228, 110.916},
	{"Казино Розовый клюв", 1817.390, 1083.230, -89.084, 2027.390, 1283.230, 110.916},
	{"Западное шоссе", 1197.390, 1163.390, -89.084, 1236.630, 2243.230, 110.916},
	{"Лос-Флорес", 2581.730, -1393.420, -89.084, 2747.740, -1135.040, 110.916},
	{"Казино Висадж", 1817.390, 1863.230, -89.084, 2106.700, 2011.830, 110.916},
	{"Прикл Пайн", 1938.800, 2624.230, -89.084, 2121.400, 2861.550, 110.916},
	{"Пляж Верона", 851.449, -1804.210, -89.084, 1046.150, -1577.590, 110.916},
	{"Перекрёсток Робада", -1119.010, 1178.930, -89.084, -862.025, 1351.450, 110.916},
	{"Линден-Сайд", 2749.900, 943.235, -89.084, 2923.390, 1198.990, 110.916},
	{"Порт ЛС", 2703.580, -2302.330, -89.084, 2959.350, -2126.900, 110.916},
	{"Уиллоуфилд", 2324.000, -2059.230, -89.084, 2541.700, -1852.870, 110.916},
	{"Кингс", -2411.220, 265.243, -9.1, -1993.280, 373.539, 200.000},
	{"Коммерческий район", 1323.900, -1842.270, -89.084, 1701.900, -1722.260, 110.916},
	{"Гора Вайнвуд", 1269.130, -768.027, -89.084, 1414.070, -452.425, 110.916},
	{"Канал Марина", 647.712, -1804.210, -89.084, 851.449, -1577.590, 110.916},
	{"Бэттери Пойнт", -2741.070, 1268.410, -4.5, -2533.040, 1490.470, 200.000},
	{"Казино 4 Дракона", 1817.390, 863.232, -89.084, 2027.390, 1083.230, 110.916},
	{"Блэкфилд", 964.391, 1203.220, -89.084, 1197.390, 1403.220, 110.916},
	{"Северное шоссе ЛВ", 1534.560, 2433.230, -89.084, 1848.400, 2583.230, 110.916},
	{"Гольф-корт Йеллоубелл", 1117.400, 2723.230, -89.084, 1457.460, 2863.230, 110.916},
	{"Айдлвуд", 1812.620, -1602.310, -89.084, 2124.660, -1449.670, 110.916},
	{"Западный Редсандс", 1297.470, 2142.860, -89.084, 1777.390, 2243.230, 110.916},
	{"Автошкола", -2270.040, -324.114, -1.2, -1794.920, -222.589, 200.000},
	{"Высокогорная лесопилка", 967.383, -450.390, -3.0, 1176.780, -217.900, 200.000},
	{"Лас-Барранкас", -926.130, 1398.730, -3.0, -719.234, 1634.690, 200.000},
	{"Казино Пираты", 1817.390, 1469.230, -89.084, 2027.400, 1703.230, 110.916},
	{"Зал суда", -2867.850, 277.411, -9.1, -2593.440, 458.411, 200.000},
	{"Гольф-клуб Ависпа", -2646.400, -355.493, 0.000, -2270.040, -222.589, 200.000},
	{"Стрип", 2027.400, 863.229, -89.084, 2087.390, 1703.230, 110.916},
	{"Хашбери", -2593.440, -222.589, -1.0, -2411.220, 54.722, 200.000},
	{"Аренда авиатранспорта ЛС", 1852.000, -2394.330, -89.084, 2089.000, -2179.250, 110.916},
	{"Комплекс Уайтвуд", 1098.310, 1726.220, -89.084, 1197.390, 2243.230, 110.916},
	{"Водохранилище ЛВ", -789.737, 1659.680, -89.084, -599.505, 1929.410, 110.916},
	{"Эль-Корона", 1812.620, -2179.250, -89.084, 1970.620, -1852.870, 110.916},
	{"Центральный район СФ", -1700.010, 744.267, -6.1, -1580.010, 1176.520, 200.000},
	{"Фостерская долина", -2178.690, -1250.970, 0.000, -1794.920, -1115.580, 200.000},
	{"Лас-Пайасадас", -354.332, 2580.360, 2.0, -133.625, 2816.820, 200.000},
	{"Валле Окултадо", -936.668, 2611.440, 2.0, -715.961, 2847.900, 200.000},
	{"Блэкфилдский перекрёсток", 1166.530, 795.010, -89.084, 1375.600, 1044.690, 110.916},
	{"Гэнтон", 2222.560, -1852.870, -89.084, 2632.830, -1722.330, 110.916},
	{"АэроВокзал СФ СФ", -1213.910, -730.118, 0.000, -1132.820, -50.096, 200.000},
	{"Восточный Редсандс", 1817.390, 2011.830, -89.084, 2106.700, 2202.760, 110.916},
	{"Восточная Эспаланда", -1499.890, 578.396, -79.615, -1339.890, 1274.260, 20.385},
	{"Дворец Калигулы", 2087.390, 1543.230, -89.084, 2437.390, 1703.230, 110.916},
	{"Казино Рояль", 2087.390, 1383.230, -89.084, 2437.390, 1543.230, 110.916},
	{"Гора Вайнвуд", 72.648, -1235.070, -89.084, 321.356, -1008.150, 110.916},
	{"Азартный район", 2437.390, 1783.230, -89.084, 2685.160, 2012.180, 110.916},
	{"Гора Вайнвуд", 1281.130, -452.425, -89.084, 1641.130, -290.913, 110.916},
	{"Центральный район СФ", -1982.320, 744.170, -6.1, -1871.720, 1274.260, 200.000},
	{"Хэнкипэнки поинт", 2576.920, 62.158, 0.000, 2759.250, 385.503, 200.000},
	{"Военный склад ГСМ", 2498.210, 2626.550, -89.084, 2749.900, 2861.550, 110.916},
	{"Шоссе Гарри-Голд", 1777.390, 863.232, -89.084, 1817.390, 2342.830, 110.916},
	{"Тоннель Бэйсайд", -2290.190, 2548.290, -89.084, -1950.190, 2723.290, 110.916},
	{"Порт ЛС", 2324.000, -2302.330, -89.084, 2703.580, -2145.100, 110.916},
	{"Гора Вайнвуд", 321.356, -1044.070, -89.084, 647.557, -860.619, 110.916},
	{"Промсклад Рэндольфа", 1558.090, 596.349, -89.084, 1823.080, 823.235, 110.916},
	{"Восточный пляж ЛС", 2632.830, -1852.870, -89.084, 2959.350, -1668.130, 110.916},
	{"Пролив Флинт-Уотер", -314.426, -753.874, -89.084, -106.339, -463.073, 110.916},
	{"Блуберри", 19.607, -404.136, 3.8, 349.607, -220.137, 200.000},
	{"Вокзал ЛВ", 2749.900, 1198.990, -89.084, 2923.390, 1548.990, 110.916},
	{"Глен Парк", 1812.620, -1350.720, -89.084, 2056.860, -1100.820, 110.916},
	{"Центральный район СФ", -1993.280, 265.243, -9.1, -1794.920, 578.396, 200.000},
	{"Западный Редсандс", 1377.390, 2243.230, -89.084, 1704.590, 2433.230, 110.916},
	{"Гора Вайнвуд", 321.356, -1235.070, -89.084, 647.522, -1044.070, 110.916},
	{"Мост Гант", -2741.450, 1659.680, -6.1, -2616.400, 2175.150, 200.000},
	{"Большой кратер ЛВ", -90.218, 1286.850, -3.0, 153.859, 1554.120, 200.000},
	{"Пересечение Флинт", -187.700, -1596.760, -89.084, 17.063, -1276.600, 110.916},
	{"Лас-Колинас", 2281.450, -1135.040, -89.084, 2632.740, -945.035, 110.916},
	{"Ж/Д депо ЛВ", 2749.900, 1548.990, -89.084, 2923.390, 1937.250, 110.916},
	{"Казино Изумрудный остров", 2011.940, 2202.760, -89.084, 2237.400, 2508.230, 110.916},
	{"Скалистый массив ЛВ", -208.570, 2123.010, -7.6, 114.033, 2337.180, 200.000},
	{"Санта-Флора", -2741.070, 458.411, -7.6, -2533.040, 793.411, 200.000},
	{"Севилльский бульвар", 2703.580, -2126.900, -89.084, 2959.350, -1852.870, 110.916},
	{"Центральный Рынок", 926.922, -1577.590, -89.084, 1370.850, -1416.250, 110.916},
	{"Квинс", -2593.440, 54.722, 0.000, -2411.220, 458.411, 200.000},
	{"Пересечение Пилсон", 1098.390, 2243.230, -89.084, 1377.390, 2507.230, 110.916},
	{"Спальный район ЛВ", 2121.400, 2663.170, -89.084, 2498.210, 2861.550, 110.916},
	{"Пилигрим", 2437.390, 1383.230, -89.084, 2624.400, 1783.230, 110.916},
	{"Блэкфилд", 964.391, 1403.220, -89.084, 1197.390, 1726.220, 110.916},
	{"Радиотелескоп", -410.020, 1403.340, -3.0, -137.969, 1681.230, 200.000},
	{"Диллимор", 580.794, -674.885, -9.5, 861.085, -404.790, 200.000},
	{"Эль-Кебрадос", -1645.230, 2498.520, 0.000, -1372.140, 2777.850, 200.000},
	{"Северная Эспланада", -2533.040, 1358.900, -4.5, -1996.660, 1501.210, 200.000},
	{"Аэропорт СФ", -1499.890, -50.096, -1.0, -1242.980, 249.904, 200.000},
	{"Изумрудная деревня", 1916.990, -233.323, -100.000, 2131.720, 13.800, 200.000},
	{"КПП ЛС-ЛВ", 1414.070, -768.027, -89.084, 1667.610, -452.425, 110.916},
	{"Восточный пляж ЛС", 2747.740, -1498.620, -89.084, 2959.350, -1120.040, 110.916},
	{"Пролив Сан-Андреас", 2450.390, 385.503, -100.000, 2759.250, 562.349, 200.000},
	{"Тенистые ручьи", -2030.120, -2174.890, -6.1, -1820.640, -1771.660, 200.000},
	{"Больница ЛС", 1072.660, -1416.250, -89.084, 1370.850, -1130.850, 110.916},
	{"Западный Рокшор", 1997.220, 596.349, -89.084, 2377.390, 823.228, 110.916},
	{"Прикл Пайн", 1534.560, 2583.230, -89.084, 1848.400, 2863.230, 110.916},
	{"Порт Истер Бейзин", -1794.920, -50.096, -1.04, -1499.890, 249.904, 200.000},
	{"Конопляная долина", -1166.970, -1856.030, 0.000, -815.624, -1602.070, 200.000},
	{"Грузовой склад ЛВ", 1457.390, 863.229, -89.084, 1777.400, 1143.210, 110.916},
	{"Прикл Пайн", 1117.400, 2507.230, -89.084, 1534.560, 2723.230, 110.916},
	{"Блуберри", 104.534, -220.137, 2.3, 349.607, 152.236, 200.000},
	{"Скалистый массив ЛВ", -464.515, 2217.680, 0.000, -208.570, 2580.360, 200.000},
	{"Центральный район СФ", -2078.670, 578.396, -7.6, -1499.890, 744.267, 200.000},
	{"Восточный Рокшор", 2537.390, 676.549, -89.084, 2902.350, 943.235, 110.916},
	{"Залив СФ", -2616.400, 1501.210, -3.0, -1996.660, 1659.680, 200.000},
	{"Парадизо", -2741.070, 793.411, -6.1, -2533.040, 1268.410, 200.000},
	{"Азартный район", 2087.390, 1203.230, -89.084, 2640.400, 1383.230, 110.916},
	{"Стрип-клуб ЛВ", 2162.390, 2012.180, -89.084, 2685.160, 2202.760, 110.916},
	{"Джанипер Хилл", -2533.040, 578.396, -7.6, -2274.170, 968.369, 200.000},
	{"Джанипер Холлоу", -2533.040, 968.369, -6.1, -2274.170, 1358.900, 200.000},
	{"Банковское отделение ЛВ", 2237.400, 2202.760, -89.084, 2536.430, 2542.550, 110.916},
	{"Восточное шоссе ЛВ", 2685.160, 1055.960, -89.084, 2749.900, 2626.550, 110.916},
	{"Пляж Верона", 647.712, -2173.290, -89.084, 930.221, -1804.210, 110.916},
	{"Фостерская долина", -2178.690, -599.884, -1.2, -1794.920, -324.114, 200.000},
	{"Арко-дель-оесте", -901.129, 2221.860, 0.000, -592.090, 2571.970, 200.000},
	{"Автосалон ЛС", -792.254, -698.555, -5.3, -452.404, -380.043, 200.000},
	{"Зловещий дворец", -1209.670, -1317.100, 114.981, -908.161, -787.391, 251.981},
	{"Дамба Шермана", -968.772, 1929.410, -3.0, -481.126, 2155.260, 200.000},
	{"Северная Эспланада", -1996.660, 1358.900, -4.5, -1524.240, 1592.510, 200.000},
	{"Финансовый район", -1871.720, 744.170, -6.1, -1701.300, 1176.420, 300.000},
	{"Гарсия", -2411.220, -222.589, -1.14, -2173.040, 265.243, 200.000},
	{"Монтгомери", 1119.510, 119.526, -3.0, 1451.400, 493.323, 200.000},
	{"Т/Ц Ручей", 2749.900, 1937.250, -89.084, 2921.620, 2669.790, 110.916},
	{"Аэропорт ЛС", 1249.620, -2394.330, -89.084, 1852.000, -2179.250, 110.916},
	{"Пляж Санта-Мария", 72.648, -2173.290, -89.084, 342.648, -1684.650, 110.916},
	{"КПП ЛС-ЛВ", 1463.900, -1150.870, -89.084, 1812.620, -768.027, 110.916},
	{"Эйнджел-Пайн", -2324.940, -2584.290, -6.1, -1964.220, -2212.110, 200.000},
	{"Заброшенный аэродром", 37.032, 2337.180, -3.0, 435.988, 2677.900, 200.000},
	{"Октан-Спрингс", 338.658, 1228.510, 0.000, 664.308, 1655.050, 200.000},
	{"Пилигрим Кам-э-Лот", 2087.390, 943.235, -89.084, 2623.180, 1203.230, 110.916},
	{"Западный Редсандс", 1236.630, 1883.110, -89.084, 1777.390, 2142.860, 110.916},
	{"Пляж Санта-Мария", 342.648, -2173.290, -89.084, 647.712, -1684.650, 110.916},
	{"Зелёный утёс", 1249.620, -2179.250, -89.084, 1692.620, -1842.270, 110.916},
	{"Аэропорт ЛВ", 1236.630, 1203.280, -89.084, 1457.370, 1883.110, 110.916},
	{"Округ Флинт", -594.191, -1648.550, 0.000, -187.700, -1276.600, 200.000},
	{"Зелёный утёс", 930.221, -2488.420, -89.084, 1249.620, -2006.780, 110.916},
	{"Паломино Крик", 2160.220, -149.004, 0.000, 2576.920, 228.322, 200.000},
	{"Военная база ЛС", 2373.770, -2697.090, -89.084, 2809.220, -2330.460, 110.916},
	{"Аэропорт СФ", -1213.910, -50.096, -4.5, -947.980, 578.396, 200.000},
	{"Комплекс Уайтвуд", 883.308, 1726.220, -89.084, 1098.310, 2507.230, 110.916},
	{"Калтон Хейтс", -2274.170, 744.170, -6.1, -1982.320, 1358.900, 200.000},
	{"Военная база СФ", -1794.920, 249.904, -9.1, -1242.980, 578.396, 200.000},
	{"Залив ЛС", -321.744, -2224.430, -89.084, 44.615, -1724.430, 110.916},
	{"Доэрти", -2173.040, -222.589, -1.0, -1794.920, 265.243, 200.000},
	{"Гора Чилиад", -2178.690, -2189.910, -47.917, -2030.120, -1771.660, 576.083},
	{"Форт-Карсон", -376.233, 826.326, -3.0, 123.717, 1220.440, 200.000},
	{"Автобазар", -2178.690, -1115.580, 0.000, -1794.920, -599.884, 200.000},
	{"Океанское побережье", -2994.490, -222.589, -1.0, -2593.440, 277.411, 200.000},
	{"Ферн-Ридж", 508.189, -139.259, 0.000, 1306.660, 119.526, 200.000},
	{"Бэйсайд", -2741.070, 2175.150, 0.000, -2353.170, 2722.790, 200.000},
	{"Аэропорт ЛВ", 1457.370, 1203.280, -89.084, 1777.390, 1883.110, 110.916},
	{"Ферма Блуберри", -319.676, -220.137, 0.000, 104.534, 293.324, 200.000},
	{"Палисады", -2994.490, 458.411, -6.1, -2741.070, 1339.610, 200.000},
	{"Скала Норстар", 2285.370, -768.027, 0.000, 2770.590, -269.740, 200.000},
	{"Карьер Хантер", 337.244, 710.840, -115.239, 860.554, 1031.710, 203.761},
	{"Аэропорт ЛС", 1382.730, -2730.880, -89.084, 2201.820, -2394.330, 110.916},
	{"Поклонная гора", -2994.490, -811.276, 0.000, -2178.690, -430.276, 200.000},
	{"Залив СФ", -2616.400, 1659.680, -3.0, -1996.660, 2175.150, 200.000},
	{"Тюрьма строгого режима", -91.586, 1655.050, -50.000, 421.234, 2123.010, 250.000},
	{"Гора Чилиад", -2997.470, -1115.580, -47.917, -2178.690, -971.913, 576.083},
	{"Гора Чилиад", -2178.690, -1771.660, -47.917, -1936.120, -1250.970, 576.083},
	{"Аэропорт СФ", -1794.920, -730.118, -3.0, -1213.910, -50.096, 200.000},
	{"Паноптикум", -947.980, -304.320, -1.1, -319.676, 327.071, 200.000},
	{"Тенистые ручьи", -1820.640, -2643.680, -8.0, -1226.780, -1771.660, 200.000},
	{"Бэк-о-Бейонд", -1166.970, -2641.190, 0.000, -321.744, -1856.030, 200.000},
	{"Гора Чилиад", -2994.490, -2189.910, -47.917, -2178.690, -1115.580, 576.083},
	{"Тьерра Робада", -1213.910, 596.349, -242.990, -480.539, 1659.680, 900.000},
	{"Округ Флинт", -1213.910, -2892.970, -242.990, 44.615, -768.027, 900.000},
	{"Гора Чиллиад", -2997.470, -2892.970, -242.990, -1213.910, -1115.580, 900.000},
	{"Пустынный округ", -480.539, 596.349, -242.990, 869.461, 2993.870, 900.000},
	{"Тьерра Робада", -2997.470, 1659.680, -242.990, -480.539, 2993.870, 900.000},
	{"Окружность СФ", -2997.470, -1115.580, -242.990, -1213.910, 1659.680, 900.000},
	{"Окружность ЛВ", 869.461, 596.349, -242.990, 2997.060, 2993.870, 900.000},
	{"Туманный округ", -1213.910, -768.027, -242.990, 2997.060, 596.349, 900.000},
	{"Окружность ЛС", 44.615, -2892.970, -242.990, 2997.060, -768.027, 900.000}
}
function get_area(x, y, z)
    for i, v in ipairs(streets) do
        if (x >= v[2]) and (y >= v[3]) and (z >= v[4]) and (x <= v[5]) and (y <= v[6]) and (z <= v[7]) then return v[1] end
    end
    return 'Неизвестно'
end
function msg_five_limit()
	if not IS_LAUNCHER_EDITION then
		send_no_vip_msg()
		play_sound()
		msg('В бесплатной версии лимит 5 элементов в текущем меню')
	end
end

function send_no_vip_msg()
	if not IS_LAUNCHER_EDITION then MODULE.FreeLimitWindow = true end -- launcher edition has no vip features, so we don't need to show the message
end

function split_text_into_lines(text, max_length)
	local lines = {}
	local current_line = ""
	for word in text:gmatch("%S+") do
		local new_line = current_line .. (current_line == "" and "" or " ") .. word
		if #new_line > max_length then
			table.insert(lines, current_line)
			current_line = word
		else
			current_line = new_line
		end
	end
	if current_line ~= "" then table.insert(lines, current_line) end
	return table.concat(lines, "\n")
end
function count_lines_in_text(text, max_length)
	local lines = {}
	local current_line = ""
	for word in text:gmatch("%S+") do
		local new_line = current_line .. (current_line == "" and "" or " ") .. word
		if #new_line > max_length then
			table.insert(lines, current_line)
			current_line = word
		else
			current_line = new_line
		end
	end
	if current_line ~= "" then table.insert(lines, current_line) end
	return tonumber(#lines)
end
function format_chat_accounts(color, text, accounts, replacement)
	local server, lastColor
	local other_account_colored = false
	for nick, servers in pairs(accounts) do
		if text:find(nick, 1, true) then
			local previous_text = text
			server = server or tonumber(getServerNumber()) or 0
			if not lastColor then
				lastColor = text:match("({%x+})[^{]*$") or ("{" .. rgba_to_hex(color) .. "}")
				if text:find('%[VIP ADV%]') or text:find('%[FOREVER%]') or text:find(':uf23%d:') then lastColor = "{FFFFFF}" end
			end
			local nickPattern = '(%f[%w_]' .. nick .. ')'
			local withId = nickPattern .. '(%[%d+%])'
			local withoutId = nickPattern .. '%f[^%w_%[]'
			if servers[server] and not text:find('%[%d+%]%s*' .. nickPattern .. '%f[^%w_]') then
				local colored = message_color_hex .. (replacement or '%1')
				text = text:gsub(withId, colored .. '%2' .. lastColor)
				text = text:gsub(withoutId, colored .. lastColor)
			else
				for srv in pairs(servers) do
					local srvPattern = '(%[0*' .. srv .. '%]%s*)'
					local prefix = (srv ~= server or replacement) and (message_color_hex .. '%1') or ('%1' .. message_color_hex)
					local colored = prefix .. (replacement or '%2')
					text = text:gsub(srvPattern .. withId, colored .. '%3' .. lastColor)
					text = text:gsub(srvPattern .. withoutId, colored .. lastColor)
				end
			end
			if text ~= previous_text and nick:lower() ~= (modules.player.data.nick or ''):lower() then
				other_account_colored = true
			end
		end
	end
	return text, other_account_colored
end
------------------------------------------ FILES&CONFIGS -------------------------------------------
function downloadFileFromUrlToPath(url, path)
	local kind = download_file
	download_file = ''
	local function on_finish_download()
		if path == config_dir .. '/Resourse/logo.png' and _G.helper_logo == false then _G.helper_logo = nil end
		if kind == 'helper' then
			msg('Загрузка новой версии хелпера успешно завершена! Перезагрузка...')
			reload_script = true
			thisScript():reload()
		elseif kind == 'smart_uk' then
			msg('Загрузка системы умной выдачи розыска для сервера ' .. message_color_hex .. getServerName(getServerNumber()) .. ' [' .. getServerNumber() ..  '] {ffffff}завершена успешно!')
			msg('Теперь вы можете использовать команду ' .. message_color_hex .. '/sum [ID игрока]')
			MODULE.Main.Window[0] = false
			play_sound()
			load_module('smart_uk')
		elseif kind == 'smart_pdd' then
			msg('Загрузка системы умной выдачи штрафов для сервера ' .. message_color_hex .. getServerName(getServerNumber()) .. ' [' .. getServerNumber() ..  '] {ffffff}завершена успешно!')
			msg('Теперь вы можете использовать команду ' .. message_color_hex .. '/tsm [ID игрока]')
			MODULE.Main.Window[0] = false
			play_sound()
			load_module('smart_pdd')
		elseif kind == 'smart_rptp' then
			msg('Загрузка системы умного срока для сервера ' .. message_color_hex .. getServerName(getServerNumber()) .. ' [' .. getServerNumber() ..  '] {ffffff}завершена успешно!')
			msg('Теперь вы можете использовать команду ' .. message_color_hex .. '/pum [ID игрока]')
			MODULE.Main.Window[0] = false
			play_sound()
			load_module('smart_rptp')
		elseif kind == 'vehicles' then
			if not doesFileExist(path) or not load_module('vehicles') or #modules.vehicles.data == 0 then
				msg('Не удалось загрузить список транспорта.')
				return
			end
			initialize_vehicles()
			msg('Загрузка всех кастомных т/с успешно завершена!')
			play_sound()
		elseif kind == 'notify' then
			if doesFileExist(config_dir .. "/Resourse/notify.mp3") then print('Звук оповещений успешно загружен!') end
		elseif kind == 'piemenu' then
			pie_ok, pie = pcall(require, 'mimgui_piemenu_mod')
			if pie_ok then 
				print('Недостающая библиотека PieMenu успешно загружена!')
				load_module('piemenu')
				settings.general.piemenu = true
				save_settings()
			end
		end
	end
	if IS_MOBILE then
		local function downloadToFile(url, path)
			local http = require("socket.http")
			local ltn12 = require("ltn12")
			local f, ferr = io.open(path, "wb")
			if not f then return false, "Не удалось создать файл: " .. tostring(ferr) end
			local ok, code, headers, status = http.request{
				method = "GET",
				url = url,
				sink = ltn12.sink.file(f)
			}
			if not ok then return false, "Ошибка запроса: " .. tostring(code) end
			if tonumber(code) ~= 200 then return false, "HTTP код: " .. tostring(code) end
			return true
		end
		local ok, err = downloadToFile(url, path)
		if ok then on_finish_download() else msg('Ошибка загрузки файла: ' .. tostring(err)) end
	else
		downloadUrlToFile(url, path, function(id, status)
			if status == 6 then on_finish_download() end
		end)
	end
end
function check_update()
    print('Проверка на наличие обновлений...')
    asyncHttpRequest(
        "GET",
        "https://mtgmods.github.io/arizona-helper/Update.json",
		{timeout = 3},
        function(response)
            local ok, updateInfo = pcall(function() return decodeJson(response.text) end)
            if not ok or type(updateInfo) ~= "table" then print('Ошибка обработки Update.json') isUpdateChecked = true return end

            local isVip = thisScript().version:find('VIP')
			local uVer = isVip and updateInfo.vip_current_version or updateInfo.current_version
			local uText = isVip and updateInfo.vip_update_info or updateInfo.update_info
			local uUrl = isVip and '' or updateInfo.update_url
            if thisScript().version ~= uVer then
              	print('Доступно обновление! | Локальная версия: ' ..  thisScript().version ..  ' | В облаке: ' .. tostring(uVer))
                msg('Доступна новая версия хелпера!')
                MODULE.Update.is_need_update = true
                MODULE.Update.url = uUrl
                MODULE.Update.version = uVer
                MODULE.Update.info = uText
                MODULE.Update.Window[0] = true
                play_sound()
            else
                print('Обновление не нужно!') isUpdateChecked = true
            end
        end,
        function(err) print('Ошибка проверки обновления: ' .. tostring(err)) isUpdateChecked = true end
    )
end
function check_resources()
	if not doesDirectoryExist(config_dir .. '/Resourse') then
		print('Создаю папку для ресурсов хелпера...')
		createDirectory(config_dir .. '/Resourse')
	end
	if not doesFileExist(config_dir .. '/Resourse/logo.png') then
		print('Подгружаю логотип хелпера...')
		downloadFileFromUrlToPath('https://mtgmods.github.io/arizona-helper/Resourse/logo.png', config_dir .. '/Resourse/logo.png')
	end
	if not doesFileExist(config_dir .. "/Resourse/notify.mp3") then
		print('Подгружаю звук оповещений хелпера...')
		downloadFileFromUrlToPath('https://mtgmods.github.io/arizona-helper/Resourse/notify.mp3', config_dir .. "/Resourse/notify.mp3")
	end
	if #modules.vehicles.data == 0 or not doesFileExist(modules.vehicles.path) then
		print('Подгружаю список кастомных т/с для определения моделей...')
		download_vehicles()
	end
	if not pie_ok and not IS_MOBILE and not doesFileExist(worked_dir .. "/lib/mimgui_piemenu_mod.lua") then
		download_file = 'piemenu'
		downloadFileFromUrlToPath('https://github.com/MTGMODS/arizona-helper/raw/refs/heads/main/Resourse/mimgui_piemenu_mod.lua', worked_dir .. "/lib/mimgui_piemenu_mod.lua")
	end
end
function import_fraction_data(mode)
	local commands = modules.commands.data
	add_unique_cmd(commands.fraction.my, get_fraction_cmds(mode, false))
	add_unique_cmd(commands.fraction_manage.my, get_fraction_cmds(mode, true))
	if (mode == 'police' or mode == 'fbi') and tonumber(getServerNumber()) > 300 then
		for _, command in ipairs(commands.fraction.my) do
			if command.cmd == 'ts' and type(command.text) == 'string' then
				command.text = command.text:gsub('^/writeticket(%s)', '/ticket%1'):gsub('&/writeticket(%s)', '&/ticket%1')
				break
			end
		end
	end
	add_default_notes(mode)
	save_module('commands')
	save_module('notes')
	modules.piemenu.data = get_fraction_pie(mode)
	save_module('piemenu')
end
function import_server_weapons()
	local data = modules.weapon.data
	local weapons = (tonumber(getServerNumber()) > 300) and data.list_rodina or data.list_arizona
	if not weapons then return false end
	for _, weapon in ipairs(weapons) do add_unique_weapon(data.list, weapon) end
	return save_module('weapon')
end
function get_fraction_pie(mode)
	local default = {
		{
			name = 'Время',
			icon = 'CLOCK',
			action = '/time'
		},
		{
			name = 'Анимка',
			icon = 'TOILET',
			action = '/piss'
		},
		{
			name = 'Т/С',
			icon = 'CAR',
			next = {
				{
					name = 'Ремка',
					icon = '',
					action = '/repcar'
				},
				{
					name = 'Канистра',
					icon = '',
					action = '/fillcar'
				}
			}
		},
		{
			name = 'Оружие',
			icon = 'GUN',
			action = '/gun'
		}
	}
	local police = {
		{
			name = 'Кричалка',
			icon = 'VOLUME_HIGH',
			action = '/ss'
		},
		{
			name = 'Миранда',
			icon = '',
			action = '/mr'
		},
		{
			name = 'Трафик стоп',
			icon = 'BULLHORN',
			next = {
				{
					name = '10-55',
					icon = '',
					action = '/55'
				},
				{
					name = '10-66',
					icon = '',
					action = '/66'
				}
			}
		},
		{
			name = 'Тайзер',
			icon = 'GUN',
			action = '/t'
		}
	}
	return (mode == 'police' or mode == 'fbi') and police or default
end
function get_fraction_cmds(selected, is_manage)
    local cmds = is_manage and {} or {
		{cmd = 'cure', description = 'Поднять игрока из стадии',  text = '/me наклоняется над человеком, и прощупывает его пульс на сонной артерии&/cure {id}&/do Пульс отсутствует.&/me начинает делать человеку непрямой массаж сердца, время от времени проверяя пульс&/do Спустя несколько минут сердце человека начало биться.&/do Человек пришел в сознание.&/todo Отлично*улыбаясь', arg = '{id}', enable = true, waiting = '2', bind = "{}"}
	}
	local data = modules.commands.data
	local templates = is_manage and data.fraction_manage or data.fraction
    local function append_commands(from_table)
        for _, cmd in ipairs(from_table) do
			table.insert(cmds, copy_default_value(cmd))
		end
    end
	if is_manage then
		if selected == 'mafia' then
			append_commands(templates.mafia)
		elseif selected == 'ghetto' then
			append_commands(templates.ghetto)
		else
			append_commands(templates.goss)
			if selected == 'fbi' then
				append_commands(templates.goss_fbi)
			elseif selected == 'prison' then
				append_commands(templates.goss_prison)
			elseif selected == 'gov' then
				append_commands(templates.goss_gov)
			end
		end
	else
		if selected == 'police' or selected == 'fbi' then
			append_commands(templates.police_or_prison)
			append_commands(templates.police)
		end
		if selected == 'fbi' then
			append_commands(templates.fbi)
			append_commands(templates.mafia)
			for index = #cmds, 1, -1 do
				local value = cmds[index]
				if value.cmd == 'lead' or value.cmd == 'unlead' then table.remove(cmds, index) end
			end
		elseif selected == 'hospital' then
			append_commands(templates.hospital)
			if tonumber(getServerNumber()) > 300 then -- удаление ненужных команды для родины рп
				for index = #cmds, 1, -1 do
					local value = cmds[index]
					if value.cmd == 'hla' or value.cmd == 'hlb' or value.cmd == 'ant' or value.cmd == 'pilot' or value.cmd == 'medin' or value.cmd == 'mt' then
						table.remove(cmds, index)
					end
				end
			end
		elseif selected == 'smi' then
			append_commands(templates.smi)
		elseif selected == 'army' then
			append_commands(templates.army)
		elseif selected == 'prison' then
			append_commands(templates.police_or_prison)
			append_commands(templates.prison)
			append_commands(templates.army)
		elseif selected == 'lc' then
			append_commands(templates.lc)
		elseif selected == 'gov' then
			append_commands(templates.gov)
		elseif selected == 'ins' then
			append_commands(templates.ins)
		elseif selected == 'fd' then
			append_commands(templates.fd)
		elseif selected == 'mafia' then
			append_commands(templates.mafia)
		elseif selected == 'ghetto' then
			append_commands(templates.ghetto)
		end
	end
    return cmds
end
function reset_fraction_commands()
	local data = modules.commands.data
	for _, list in ipairs({data.fraction.my, data.fraction_manage.my}) do
		for _, command in ipairs(list) do unregister_command(command.cmd, command) end
		clear_table(list)
	end
end
function add_unique_cmd(tbl, cmds)
	for _, cmd in ipairs(cmds) do
		local exists = false
		for _, v in ipairs(tbl) do if v.cmd == cmd.cmd then exists = true break end end
		if not exists then table.insert(tbl, cmd) end
	end
end
function add_unique_note(tbl, note)
	for _, v in ipairs(tbl) do if v.note_name == note.note_name then return end end
	table.insert(tbl, note)
end
function add_unique_weapon(list, weapon)
	for _, existing in ipairs(list) do if existing.id == weapon.id then return false end end
	table.insert(list, weapon)
end
function add_default_notes(module)
	if module ~= 'none' then
		local money = {
			note_name = 'Зарплата в фракции',
			note_text = 'Почему ваша зарплата может быть меньше, чем указано:&-20 процентов если нет жилья (дом/отель/трейлер)&-20/-40 процентов если у вас есть выговоры&-10 процентов из-за фикса экономики от разрабов&&Способы повысить свою зарплату во фракции:&+10 процентов если арендовать номер в отеле&+7 процентов если вступить в семью с фам.флагом&+15 процентов если есть \"Военный билет\"&+11 процентов если есть \"Грамота Ветерана\"&+3 процента если есть акс \"Оранжевая магическая шляпа\"&+10/+15/+20/+25/+26/+30/+35 процентов если купить охранника&- Повышайтесь на ранг повыше :)'
		}
		add_unique_note(modules.notes.data, money)
	end
	if module == 'police' or module == 'fbi' or module == 'prison' or module == 'army' then
		local situate_codes = {
			note_name = 'Ситуационные коды',
			note_text = 'CODE 0 - Офицер ранен.&CODE 1 - Офицер в бедственном положении, нужна помощь всех юнитов.&CODE 2 - Обычный вызов [без сирен/стробоскопов/соблюдение ПДД].&CODE 2 HIGH - Приоритетный вызов [без сирен/стробоскопов/соблюдение ПДД].&CODE 3 - Срочный вызов [сирены, стробоскопы, игнорирования ПДД].&CODE 4 - Стабильно, помощь не требуется.&Code 4 ADAM - Помощь не требуется, но офицеры поблизости должны быть готовы оказать помощь.&CODE 5 - Офицерам держаться подальше от опасного места.&CODE 6 - Задерживаюсь на месте [включая локацию и причину, например, 911].&CODE 7 - Перерыв на обед.&CODE 30 - Срабатывание "тихой" сигнализации на месте происшествия.&CODE 30 RINGER - Срабатывание "громкой" сигнализации на месте происшествия.&CODE 37 - Обнаружение угнанного т/с.&Code TOM - Офицеру требуется Тайзер.'
		}
		local teen_codes = {
			note_name = 'Тен-коды',
			note_text = '10-1 - Сбор всех офицеров на дежурстве.&10-2 - Вышел в патруль.&10-2R - Закончил патруль.&10-3 - Радиомолчание.&10-4 - Принято.&10-5 - Повторите.&10-6 - Не принято/неверно/нет.&10-7 - Ожидайте.&10-8 - Недоступен/занят.&10-14 - Запрос транспортировки.&10-15 - Подозреваемые арестованы.&10-18 - Требуется поддержка дополнительных юнитов.&10-20 - Локация.&10-21 - Статус и местонахождение.&10-22 - Выдвигайтесь к локации.&10-27 - Меняю маркировку патруля.&10-30 - Дорожно-транспортное происшествие.&10-40 - Большое скопление людей (более 4).&10-41 - Нелегальная активность.&10-46 - Провожу обыск.&10-55 - Трафик стоп.&10-57 VICTOR - Погоня за автомобилем.&10-57 FOXTROT - Пешая погоня.&10-66 - Трафик стоп повышенного риска.&10-70 - Запрос поддержки.&10-71 - Запрос медицинской поддержки.&10-88 - Теракт/ЧС.&10-99 - Ситуация урегулирована.&10-100 Временно недоступен для вызовов.'
		}
		add_unique_note(modules.notes.data, situate_codes)
		add_unique_note(modules.notes.data, teen_codes)
	end
	if module == 'police' or module == 'fbi' then
		local markup_patrool = { note_name = 'Маркировки патруля', note_text = 'Основные:&ADAM [A] - Патруль из 2/3 офицеров на крузере.&LINCOLN [L] - Одиночный патруль на крузере.&MARY [M] - Одиночный патруль на мотоцикле.&KING [K] - Патруль SWAT (PLATOON-D) на любом служебном т/с, включая бронетехнику.&HENRY [H] - Высокоскоростной патруль.&AIR [AIR] - Воздушный патруль.&Air Support Division [ASD] - Воздушная поддержка.&&Дополнительные:&CHARLIE [C] - Группа захвата.&ROBERT [R] - Отдел Детективов.&SUPERVISOR [SV] - Руководящий состав.&DAVID [D] - Специальный отдел SWAT.&EDWARD [E] - Эвакуатор полиции.&NORA [N] - немаркированная единица патруля.'}
		add_unique_note(modules.notes.data, markup_patrool)
	end
	save_module('notes')
end
function delete_old_helpers()
	local errors = {}
	local current_path = thisScript().path:gsub('\\', '/')
	local correct_path = worked_dir .. '/Arizona Helper.lua'
	local current_normalized = current_path:gsub('/+', '/'):gsub('/$', '')
	local target_normalized = correct_path:gsub('/+', '/'):gsub('/$', '')
	local same_path = current_normalized == target_normalized
	if not same_path and not IS_MOBILE then same_path = current_normalized:lower() == target_normalized:lower() end
	if not same_path and not (IS_MOBILE and worked_dir:find('neomloader', 1, true)) then
		if doesFileExist(correct_path) then
			os.remove(correct_path)
			local renamed, err = os.rename(current_path, correct_path)
			if not renamed then table.insert(errors, 'Не удалось переименовать ' .. current_path .. ': ' .. tostring(err or 'rename failed')) end
		else
			local renamed, err = os.rename(current_path, correct_path)
			if not renamed then table.insert(errors, 'Не удалось переименовать ' .. current_path .. ': ' .. tostring(err or 'rename failed')) end
		end
	end
	local old_helpers = {'Justice', 'Hospital', 'SMI', 'AS', 'FD', 'GOV', 'Government', 'Mafia', 'Prison'}
	for _, name in ipairs(old_helpers) do
		for _, path in ipairs({worked_dir .. '/' .. name .. ' Helper.lua', worked_dir .. '/' .. name .. '_Helper.lua'}) do
			local removed, err = remove_file_if_present(path)
			if not removed then table.insert(errors, 'Не удалось удалить ' .. path .. ': ' .. tostring(err)) end
		end
	end
	local old_integrated_scripts = {'CleverSight', 'MyAccent', 'AutoDoor', 'CamHack', 'Time & Weather', 'WeaponsRP', 'Offline Uninvite', 'Mimgui ScoreBoard'}
	for _, name in ipairs(old_integrated_scripts) do
		local path = worked_dir .. '/' .. name .. '.lua'
		local removed, err = remove_file_if_present(path)
		if not removed then table.insert(errors, 'Не удалось удалить ' .. path .. ': ' .. tostring(err)) end
	end
	if #errors > 0 then for _, err in ipairs(errors) do print('' .. err) end end
end
function delete_helper_data(checker)
	local paths = {
		config_dir .. '/Settings.json', config_dir .. '/Player.json',
		config_dir .. '/Commands.json', config_dir .. '/Buttons.json',
		config_dir .. '/Departament.json', config_dir .. '/PieMenu.json',
		config_dir .. '/Notes.json', config_dir .. '/Vehicles.json',
		config_dir .. '/Weapon.json', config_dir .. '/Crosshair.json',
		config_dir .. '/Scoreboard.json', config_dir .. '/Ads.json',
		config_dir .. '/TimeWeather.json', config_dir .. '/CamHack.json',
		config_dir .. '/Update.json', config_dir .. '/SmartUK.json',
		config_dir .. '/SmartPDD.json', config_dir .. '/SmartRPTP.json'
	}
	if checker then
		table.insert(paths, config_dir .. '/Resourse/notify.mp3')
		table.insert(paths, config_dir .. '/Resourse/logo.png')
		table.insert(paths, thisScript().path)
	end
	local errors = {}
	for _, path in ipairs(paths) do
		local removed, err = remove_file_if_present(path)
		if not removed then table.insert(errors, path .. ': ' .. tostring(err)) end
	end
	if #errors == 0 then
		if checker then msg('Все файлы хелпера успешно удалены!') else msg('Сброс настроек...') end
	else
		msg('Не удалось удалить некоторые файлы; подробности в логе.')
		for _, err in ipairs(errors) do print('Не удалось удалить ' .. err) end
	end
	if checker then
		reload_script = true
		thisScript():unload()
	else
		reload_script = true
		thisScript():reload()
	end
	return #errors == 0
end
function save_screenshot()
	if not IS_MOBILE then
		setVirtualKeyDown(119, true) -- F8
		wait(50)
		setVirtualKeyDown(119, false)
		return true
	end
	local loaded, screenshot = pcall(require, 'android.screenshot')
	if not loaded then
		print('[Screenshot] ' .. tostring(screenshot))
		msg('Установите библиотеку скриншотов в neomloader/lib или обновите лаунчер.')
		return false
	end
	local saved, reason = screenshot.save(function() return MODULE.Binder.state.isStop end)
	if MODULE.Binder.state.isStop then return false end
	if saved then
		msg('Скриншот сохранён в Галерею: Pictures/Arizona Helper.')
	else
		msg(reason and u8:decode(reason) or 'Не удалось сохранить скриншот.')
	end
	return saved
end
---------------------------------------- FRACTION FUNCTIONS ----------------------------------------
if isMode('police') or isMode('fbi') then
	function form_su(name, playerID, message)
		local lvl, id, reason = message:match('Прошу обьявить в розыск (%d) степени дело N(%d+)%. Причина%: (.+)')
		local rank = (isMode('fbi') and 4 or 5)
		if modules.player.data.fraction_rank_number >= rank then
			MODULE.SumMenu.form_su = id .. ' ' .. lvl .. ' ' .. reason
			msg('Используйте ' .. message_color_hex .. '/givefsu ' .. playerID .. ' {ffffff}чтобы выдать розыск по запросу офицера ' .. message_color_hex .. name)
			play_sound()
		else
			msg('Для выдачи розыска по запросу нужно иметь ' .. rank .. '-й ранг, но вы только ' .. modules.player.data.fraction_rank_number .. '-й ранг :(')
		end
	end
end
if isMode('hospital') then
	function heal_handler(nick, id, message)
		if (nick and id and message and tonumber(id) ~= select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))) then
			local function check_end_time()
				lua_thread.create(function()
					wait(5000)
					if MODULE.HealChat.bool then
						MODULE.HealChat.Window[0] = false
						MODULE.HealChat.bool = false
						msg('Вы не успели вылечить игрока ' .. nick)
					end
				end)
			end
			for hello_bro, keyword in ipairs(MODULE.HealChat.worlds) do
				if message:rupper():find(keyword:rupper()) then
					if IS_MOBILE then
						msg('Чтобы вылечить игрока ' .. nick .. ', в течение 5 секунд нажмите кнопку')
						MODULE.HealChat.player_id = id
						MODULE.HealChat.bool = true
						MODULE.HealChat.Window[0] = true
						check_end_time()
					elseif hotkey_ok then
						msg('Чтобы вылечить игрока ' .. nick .. ', нажмите ' .. message_color_hex .. getNameKeysFrom(settings.binds.action) .. ' {ffffff}в течение 5 секунд!')
						show_notify('info', 'Arizona Helper', 'Нажмите ' .. getNameKeysFrom(settings.binds.action) .. ' чтобы быстро вылечить игрока', 5000)
						MODULE.HealChat.player_id = id
						MODULE.HealChat.bool = true
						check_end_time()
					end
					return
				end
			end
		end
	end
end
if isMode('fd') then
	function getFireLocation(id)
		count = 0
		for line in MODULE.Fires.locations:gmatch('.-\n') do
			if id == count then
				local line2 = line:match('%].+%](.+){.+{.+{'):gsub("^%s+", ""):gsub("%s+$", "")
				MODULE.Fires.location = line2 or 'пожар'
				if MODULE.Fires.lvl == -1 then
					if line:find('%*%*%*') then
						MODULE.Fires.lvl = 3
					elseif line:find('%*%*') then
						MODULE.Fires.lvl = 2
					elseif line:find('%*') then
						MODULE.Fires.lvl = 1
					end
				end
				if settings.fd.doklads.togo then sampProcessChatInput('/doklad_fires_togo') end
				return
			else
				count = count + 1
			end
		end
	end
end
if isMode('smi') then
	function try_send_ad(text)
		if text == '' then
			msg('Невозможно отправить пустое объявление!')
			play_sound()
			return false
		end
		if text == MODULE.SmiEdit.last_ad_text then
			MODULE.SmiEdit.ad_repeat_count = MODULE.SmiEdit.ad_repeat_count + 1
		else
			MODULE.SmiEdit.ad_repeat_count = 0
			MODULE.SmiEdit.last_ad_text = text
		end
		if MODULE.SmiEdit.ad_repeat_count >= 51 then
			msg('Не удалось отправить объяву, у вас слишком много спецсимволов (цифры/точки/кавычки)!')
			play_sound()
			MODULE.SmiEdit.last_ad_text = ''
			MODULE.SmiEdit.ad_repeat_count = 0
			if modules.ads_history.data then
				for index, ad in ipairs(modules.ads_history.data) do
					if ad and ad.text and ad.text == MODULE.SmiEdit.ad_message then
						ad.text = ad.my_text
						save_module('ads_history')
						break
					end
				end
			else
				msg('Сломался файл ' .. modules.ads_history.path)
				msg('Удалите его, либо если шарите, то найдите ошибку и исправьте (файл в кодировке 1251)')
				play_sound()
			end
			return false
		end
		MODULE.SmiEdit.is_active_ad = false
		sampSendDialogResponse(MODULE.SmiEdit.ad_dialog_id, 1, 0, text)
		set_cursor_input_text(MODULE.SmiEdit.input_edit_text, '')
		return true
	end
	function try_save_ad(original_text, edited_text)
		if not original_text or not edited_text then return false end

		if not modules.ads_history.data then
			msg('Сломался файл ' .. modules.ads_history.path)
			msg('Удалите его, либо если шарите, то найдите ошибку и исправьте (файл в кодировке 1251)')
			play_sound()
			return false
		end

		for _, ad in ipairs(modules.ads_history.data) do
			if ad and ad.text and ad.text == original_text then return false end
		end

		table.insert(modules.ads_history.data, 1, {text = original_text, my_text = edited_text})
		save_module('ads_history')
		return true
	end
	function wait_vip_ad_pause()
		msg('Ожидаю завершения серверной паузы после VIP-объявления...')
		play_sound()
		while MODULE.SmiEdit.vip_pause do wait(0) end
	end
	function send_editor_ad()
		local ad_text = u8:decode(ffi.string(MODULE.SmiEdit.input_edit_text))
		if ad_text == '' then
			msg('Невозможно отправить пустое объявление!')
			play_sound()
			return
		end
		if MODULE.SmiEdit.vip_pause then
			MODULE.SmiEdit.Window[0] = false
			lua_thread.create(function()
				wait_vip_ad_pause()
				if try_send_ad(ad_text) then try_save_ad(MODULE.SmiEdit.ad_message, ad_text) else MODULE.SmiEdit.Window[0] = true end
			end)
		else
			if try_send_ad(ad_text) then
				try_save_ad(MODULE.SmiEdit.ad_message, ad_text)
				MODULE.SmiEdit.Window[0] = false
			end
		end
	end
end
-------------------------------------------- CROSSHAIR ---------------------------------------------
local CROSSHAIR_OFFSETS = {
	x86 --[[ PC ]] = {
		r = { 0x58E301, 0x58E3DA, 0x58E433, 0x58E47C },
		g = { 0x58E2F6, 0x58E3D1, 0x58E42A, 0x58E473 },
		b = { 0x58E2F1, 0x58E3C8, 0x58E425, 0x58E466 },
		a = { 0x58E2EC, 0x58E3BF, 0x58E420, 0x58E461 }
	},
	arm --[[ MonetLoader ]] = {
		r = { 0x437416, 0x437486, 0x437812, 0x437874, 0x4378A2, 0x4378CC },
		g = { 0x437418, 0x437488, 0x437814, 0x437876, 0x4378A4, 0x4378CE },
		b = { 0x43741A, 0x43748C, 0x437816, 0x43787A, 0x4378A6, 0x4378D0 },
		a = { 0x437412, 0x43780E }
	}
}
function writeUint8(list, base, value)
    for i = 1, #list do memory.setuint8(base + list[i], value, true) end
end
function changeCrosshairColor(color)
	if color ~= MODULE.Crosshair.last_sight_color then
		MODULE.Crosshair.last_sight_color = color
		local r, g, b, a = color[1], color[2], color[3], 255
		local offsets = CROSSHAIR_OFFSETS[jit.arch]
		local base = MONET_GTASA_BASE or 0
		if jit.arch ~= 'arm64' then
			writeUint8(offsets.r, base, r)
			writeUint8(offsets.g, base, g)
			writeUint8(offsets.b, base, b)
			writeUint8(offsets.a, base, a)
		end
	end
end
function isActiveCrosshairMode()
	local camMode = IS_MOBILE and sam.camera.aCams[0].nMode or memory.getint16(0xB6F1A8, false)
	return camMode == 53
end
---------------------------------------------- EVENTS ----------------------------------------------
function emulationCEF(str)
	-- by wojciech?
	local bs = raknetNewBitStream()
	raknetBitStreamWriteInt8(bs, 220)
	raknetBitStreamWriteInt8(bs, 18)
	raknetBitStreamWriteInt16(bs, #str)
	raknetBitStreamWriteString(bs, str)
	raknetBitStreamWriteInt32(bs, 0)
	raknetSendBitStream(bs)
	raknetDeleteBitStream(bs)
end
function visualCEF(str, is_encoded)
	-- by wojciech?
	local bs = raknetNewBitStream()
	raknetBitStreamWriteInt8(bs, 17)
	raknetBitStreamWriteInt32(bs, 0)
	raknetBitStreamWriteInt16(bs, #str)
	raknetBitStreamWriteInt8(bs, is_encoded and 1 or 0)
	if is_encoded then raknetBitStreamEncodeString(bs, str) else raknetBitStreamWriteString(bs, str) end
	raknetEmulPacketReceiveBitStream(220, bs)
	raknetDeleteBitStream(bs)
end
function show_notify(type, title, text, time)
	if IS_MOBILE then
		--[[
		if type == 'info' then
			type = 3
		elseif type == 'error' then
			type = 2
		elseif type == 'success' then
			type = 1
		end
		local bs = raknetNewBitStream()
		raknetBitStreamWriteInt8(bs, 62)
		raknetBitStreamWriteInt8(bs, 6)
		raknetBitStreamWriteBool(bs, true)
		raknetEmulPacketReceiveBitStream(220, bs)
		raknetDeleteBitStream(bs)
		local json = encodeJson({
			styleInt = type,
			title = title,
			text = text,
			duration = time
		})
		local interfaceid = 6
		local subid = 0
		local bs = raknetNewBitStream()
		raknetBitStreamWriteInt8(bs, 84)
		raknetBitStreamWriteInt8(bs, interfaceid)
		raknetBitStreamWriteInt8(bs, subid)
		raknetBitStreamWriteInt32(bs, #json)
		raknetBitStreamWriteString(bs, json)
		raknetEmulPacketReceiveBitStream(220, bs)
		raknetDeleteBitStream(bs)
		]]
	else
		local function escape_js(s) return s:gsub("\\", "\\\\"):gsub('"', '\\"') end
		local safe_type = escape_js(type)
		local safe_title = escape_js(title)
		local safe_text = escape_js(text)
		local safe_time = tostring(time)
		local str = ('window.executeEvent("event.notify.initialize", "[\\"%s\\", \\"%s\\", \\"%s\\", \\"%s\\"]");'):format(safe_type, safe_title, safe_text, safe_time)
		visualCEF(str, true)
	end
end
function mention_id_transform(text)
    return string.gsub(text, "@(%S+)", function(target) -- взято из скрипта Chat Mentions by Cosmo
        local id, tail = string.match(target, "^(%d+)(%p*)$")
        local player_id = tonumber(id)
        if player_id then
            local result = tostring(player_id)
            local self_id = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
            if sampIsPlayerConnected(player_id) then
                local nick = sampGetPlayerNickname(player_id)
                result = string.gsub(nick, "^%[.*%]", "")
            elseif player_id == self_id then
                result = sampGetPlayerNickname(self_id)
            end
            return ("@%s%s"):format(result, tail)
        end
    end)
end
function sampev.onSetWorldTime(hour)
	if settings.general.time_weather and not modules.time_weather.data.block_time then MODULE.TimeWeather.time = hour end
end
function sampev.onSetWeather(weather)
	if settings.general.time_weather and not modules.time_weather.data.block_weather then MODULE.TimeWeather.weather = weather end
end
function sampev.onShowTextDraw(id, data)
	if MODULE.DEBUG then
		sampAddChatMessage('[Показ текстдрава] {ffffff}ID ' .. id .. " | Текст " .. data.text .. ' | Модель ' .. data.modelId .. " |")
		print("[ShowTextDraw] ID " .. id .. " | Text " .. data.text .. ' | ModelID ' .. data.modelId .. " |")
	end
	if data.text:find('~n~~n~~n~~n~~n~~n~~n~~n~~w~Style: ~r~Sport!') then
		msg('Активирован спортивный режим езды!')
		return false
	end
	if data.text:find('~n~~n~~n~~n~~n~~n~~n~~n~~w~Style: ~g~Comfort!') then
		msg('Активирован комфортный режим езды!')
		return false
	end
end
function sampev.onSendClickTextDraw(textdrawId)
	if MODULE.DEBUG then
		sampAddChatMessage('[Нажатие на текстдрав] {ffffff}ID ' .. textdrawId)
		print('[ClickTextDraw] ID ' .. textdrawId)
	end
end
function sampev.onSendTakeDamage(playerId, damage, weapon)
	if MODULE.DEBUG then
		sampAddChatMessage('[Получение урона] {ffffff}ID ' .. playerId .. " | Урон " .. damage .. " | Оружие " .. weapon)
		print('[TakeDamage] ID ' .. playerId .. " | Damage " .. damage .. " | Weapon " .. weapon)
	end
	if playerId ~= 65535 then
		playerId2 = playerId1
		playerId1 = playerId
		if isParamSampID(playerId) and playerId1 ~= playerId2 and weapon then
			local weapon_name = get_name_weapon(weapon)
			if weapon_name then
				msg('Игрок ' .. sampGetPlayerNickname(playerId) .. '[' .. playerId .. '] напал на вас, используя ' .. weapon_name .. '['.. weapon .. ']!')
				if isMode('police') or isMode('fbi') or isMode('army') or isMode('prison') then
					if ((MODULE.Patrool.Window[0]) and (MODULE.Patrool.ComboCode[0] ~= 0)) then
						msg('Ваш ситуационный код изменён на CODE 0.')
						MODULE.Patrool.ComboCode[0] = 0
						MODULE.Patrool.code = 'CODE 0'
					end
					if ((MODULE.Post.Window[0]) and (MODULE.Post.ComboCode[0] ~= 0)) then
						msg('Ваш ситуационный код изменён на CODE 0.')
						MODULE.Post.ComboCode[0] = 0
						MODULE.Post.code = 'CODE 0'
					end
					if ((isMode('police') or isMode('fbi')) and settings.mj.auto_doklad_damage) or (((isMode('army') or isMode('prison')) and settings.md.auto_doklad_damage)) then
						sampProcessChatInput('/doklad_code0 ' .. playerId .. ' ' .. weapon_name)
					end
				end
			end
		end
	end
end
function sampev.onSendGiveDamage(playerId, damage, weapon, bodypart)
	if MODULE.DEBUG then
		sampAddChatMessage('[Нанесение урона] {ffffff}ID ' .. playerId .. " | Урон " .. damage .. " | Оружие " .. weapon .. " | Часть тела " .. bodypart)
		print('[GiveDamage] ID ' .. playerId .. " | Damage " .. damage .. " | Weapon " .. weapon .. " | Body " .. bodypart)
	end
end
function sampev.onServerMessage(color, text)
	if MODULE.DEBUG then
		sampAddChatMessage('[Сообщение сервера] {ffffff}Цвет ' .. color .. " | Текст " .. text)
		print('[ServerMessage] Color ' .. color .. " | Text " .. text)
	end

	if IS_MOBILE then
		if CHECK_ID and text:find('^%[(%d+)%]') then
			MODULE.MOBILE_PLAYER_ID = tonumber(text:match('^%[(%d+)%]'))
			CHECK_ID = false
			return false
		end
		if text:find('{DFCFCF}[Подсказка] {DC4747}Вы можете задать вопрос в нашу техническую поддержку /report', 1, true) and modules.player.data.nick ~= '' then -- /rec
			CHECK_ID = true
			sampSendChat('/id ' .. modules.player.data.nick)
		end
	end

	if MODULE.Scoreboard.call_checker and text:find("{FFFFFF}(.+)%[(%d+)%]:    {33CCFF}(%d+)") then
		local number = string.match(text, '{33CCFF}(%d+)')
		sampSendChat("/call "..number)
		MODULE.Scoreboard.call_checker = false
		return false
	end

	if settings.general.mention then
		if text:find('@all', 1, true) or (MODULE.Binder.tag.my_nick() ~= '' and text:find('@' .. MODULE.Binder.tag.my_nick(), 1, true)) then
			msg('Кто-то упомянул вас в чате!')
			play_sound()
		end
	end

	if modules.player.data.fraction_rank_number >= 9 then
		if settings.general.auto_uninvite then
			local function auto_uninvite_handler(tag, name, playerID, message)
				if (message:rupper():find("ПСЖ") or message:rupper():find("УВАЛ") or message:rupper():find("УВОЛЬТЕ")) and not message:find("отправьте") and not message:find("уволен") then
					MODULE.LeadTools.auto_uninvite.msg3 = MODULE.LeadTools.auto_uninvite.msg2
					MODULE.LeadTools.auto_uninvite.msg2 = MODULE.LeadTools.auto_uninvite.msg1
					MODULE.LeadTools.auto_uninvite.msg1 = text
					if (MODULE.LeadTools.auto_uninvite.msg3 == text) and (MODULE.LeadTools.auto_uninvite.player_id == playerID) then
						if not MODULE.LeadTools.auto_uninvite.checker then
							MODULE.LeadTools.auto_uninvite.checker = true
							MODULE.LeadTools.auto_uninvite.pending_player_id = tonumber(playerID)
							sampSendChat('/fmute ' .. playerID .. ' 1 ПСЖ')
						end
					elseif tag == "R" then
						MODULE.LeadTools.auto_uninvite.player_id = playerID
						sampSendChat("/rb " .. name .. "[" .. playerID .. "], отправьте /rb +++ чтобы уволится ПСЖ!")
					elseif tag == "F" then
						MODULE.LeadTools.auto_uninvite.player_id = playerID
						sampSendChat("/fb " .. name .. "[" .. playerID .. "], отправьте /fb +++ чтобы уволится ПСЖ!")
					end
				elseif ((message == "(( +++ ))" or  message == "(( +++. ))") and (MODULE.LeadTools.auto_uninvite.player_id == playerID)) then
					if not MODULE.LeadTools.auto_uninvite.checker then
							MODULE.LeadTools.auto_uninvite.checker = true
						MODULE.LeadTools.auto_uninvite.pending_player_id = tonumber(playerID)
						sampSendChat('/fmute ' .. playerID .. ' 1 ПСЖ')
					end
				end
			end
			if text:find("^%[(.-)%] (.-) (.-)%[(.-)%]: (.+)") and color == 766526463 then -- /f /fb /r /rb без тега 
				local tag, rank, name, playerID, message = string.match(text, "%[(.-)%] (.+) (.-)%[(.-)%]: (.+)")
				auto_uninvite_handler(tag, name, playerID, message)
			elseif text:find("^%[(.-)%] %[(.-)%] (.+) (.-)%[(.-)%]: (.+)") and color == 766526463 then -- /r /f с тегом
				local tag, tag2, rank, name, playerID, message = string.match(text, "%[(.-)%] %[(.-)%] (.+) (.-)%[(.-)%]: (.+)")
				auto_uninvite_handler(tag, name, playerID, message)
			end
			if text:find("(.+) заглушил%(а%) игрока (.+) на 1 минут. Причина: ПСЖ") and MODULE.LeadTools.auto_uninvite.checker then
				local pending_player_id = MODULE.LeadTools.auto_uninvite.pending_player_id
				local text2 = text:gsub('{......}', '')
				local player_id = text2:match("%[(%d+)%] заглушил")
				if pending_player_id and tonumber(player_id) == MODULE.Binder.tag.my_id() then
					msg('Увольняю игрока ' .. sampGetPlayerNickname(pending_player_id or MODULE.LeadTools.auto_uninvite.player_id) .. '!')
					MODULE.LeadTools.auto_uninvite.checker = false
					MODULE.LeadTools.auto_uninvite.pending_player_id = nil
					find_and_use_command("/uninvite {id} {arg}", (pending_player_id .. ' ПСЖ'))
				else
					msg('Другой заместитель/лидер уже увольняет игрока ' .. sampGetPlayerNickname(pending_player_id or MODULE.LeadTools.auto_uninvite.player_id) .. '!')
					MODULE.LeadTools.auto_uninvite.checker = false
					MODULE.LeadTools.auto_uninvite.pending_player_id = nil
				end
			end
		end
	end


	if isMode('smi') then
		if text:find('Вы получите {33AA33}.+после.+редактирования объявления.') then
			msg('Теперь отредактируйте это автоматическое обьявление, чтобы получить за него деньги!')
			MODULE.SmiEdit.is_active_auto_ad = true
			return false
		end
		if text:find('^На обработку объявлений пришло ') or text:find('^{C17C2D}На обработку объявлений пришло сообщение от руководства страховой компании%: (.+)')
		or text:find('^VIP объявление:') or text:find('^Стандартное объявление:') then -- rodina
			local nick = text:match('от: ([^{%(]+)') or text:match('компании: (.+)') or text:match('%, от%: (.+)%[') or ''
			if settings.smi.notify_new_ads then play_sound() end
			msg('Поступило новое объявление от игрока ' .. message_color_hex .. nick)
			return false
		end
		if text:find('^%[Ошибка%] %{ffffff%}Это объявление уже редактирует (.+).') then
			local nick = text:match('редактирует (.+).')
			msg('Это объявление уже редактирует игрок ' .. message_color_hex  .. nick)
			return false
		end
		if text:find('^{FCAA4D}%[VIP%] Объявление%:') or text:find('^:uf23c: ') then
			lua_thread.create(function()
				MODULE.SmiEdit.vip_pause = true
				wait(10000)
				MODULE.SmiEdit.vip_pause = false
			end)
		end
	end

	if (isMode('police') or isMode('fbi')) then
		if text:find("^%[(.-)%] (.-) (.-)%[(.-)%]: Прошу обьявить в розыск (%d) степени дело N(%d+)%. Причина%: (.+)") then
			local tag, rank, name, playerID, message = string.match(text, "%[(.-)%] (.+) (.-)%[(.-)%]: (.+)")
			form_su(name, playerID, message)
		elseif text:find("^%[(.-)%] %[(.-)%] (.+) (.-)%[(.-)%]: Прошу обьявить в розыск (%d) степени дело N(%d+)%. Причина%: (.+)") then
			local tag, tag2, rank, name, playerID, message = string.match(text, "%[(.-)%] %[(.-)%] (.+) (.-)%[(.-)%]: (.+)")
			form_su(name, playerID, message)
		end
		if text:find('^Местоположение (.+) отмечено на карте красным маркером') then
			printStringNow(MODULE.Wanted.afind and 'AUTO FIND' or 'FIND', 500)
			return false
		end
		if ((MODULE.Wanted.checker) and (text:find('^%[Ошибка%] %{FFFFFF%}Используй: %/wanted %[уровень розыска 1%-6%]') or text:find('^%[Ошибка%] %{FFFFFF%}Используйте: %/wanted %[уровень розыска 1%-6%]'))) then
			return false
		end
		if ((MODULE.Wanted.checker) and (text:find('^%[Ошибка%].+Игроков с таким уровнем розыска нету'))) then 
			return false 
		end
		if MODULE.Patrool.active and text:find('На этом автомобиле уже установлена маркировка', 1, true) and isCharInAnyCar(PLAYER_PED) then
			local vehicle = storeCarCharIsInNoSave(PLAYER_PED)
			local patrol_start = MODULE.Patrool.start_time
			msg('Меняю маркировку в транспорте...')
			sampSendChat('/delvdesc')
			lua_thread.create(function()
				wait(5000)
				if MODULE.Patrool.active and MODULE.Patrool.start_time == patrol_start and isCharInAnyCar(PLAYER_PED) and storeCarCharIsInNoSave(PLAYER_PED) == vehicle then
					sampSendChat('/vdesc ' .. MODULE.Binder.tag.get_patrool_mark())
				end
			end)
		end
		if text:find('^%[Информация%] {ffffff}Вы подобрали обломок, теперь вам нужно отнести его и {ff0000}положить в общую кучу') then
			msg('Вы подобрали завал, теперь вам нужно отнести его в общую кучу!')
			return false
		end
		if text:find('^%[Информация%] {ffffff}Вы положили обломок в общую кучу, отправляйтесь к следующему завалу.') then
			msg('Вы положили завал в общую кучу, теперь отправляйтесь к следующему завалу.')
			return false
		end
		local arrested_nick = text:match('^>> Вы посадили игрока (.+) в тюрьму на %d+ минут')
		if arrested_nick then
			if settings.mj.auto_time then
				lua_thread.create(function()
					wait(500)
					sampSendChat('/time')
				end)
			end
		end
		if settings.mj.auto_time then
			local nick = MODULE.Binder.tag.my_nick():gsub('%[.+%]', '')
			if text:find("^ " .. nick .. ' обыскивает (.+)') 
			or text:find("^" .. nick .. ' проверяет документы у (.+)') 
			or text:find("^%[Розыск%] (.+) Обвинитель%: " .. nick) then
				sampSendChat('/time')
			end
		end

	end
 	
	if isMode('hospital') then
		if text:find('^Очевидец сообщает о пострадавшем человеке в районе (.+) %((.+)%).') then
			MODULE.GoDeath.locate, MODULE.GoDeath.city = text:match('Очевидец сообщает о пострадавшем человеке в районе (.+) %((.+)%).')
			return false
		elseif text:find('^Очевидец сообщает о пострадавшем человеке%, геолокация%: (.+)') then -- rodina
			MODULE.GoDeath.locate, MODULE.GoDeath.city = "неизвестном", text:match('геолокация%: (.+)')
			return false
		end
		if text:find('^%(%( Чтобы принять вызов, введите /godeath (%d+). Оплата за вызов (.+) %)%)') then
			local price_godeath = ''
			MODULE.GoDeath.player_id, price_godeath = text:match('%(%( Чтобы принять вызов, введите /godeath (%d+). Оплата за вызов (.+) %)%)')
			MODULE.GoDeath.player_id = tonumber(MODULE.GoDeath.player_id)
			local cmd = '/godeath'
			for _, command in ipairs(modules.commands.data.fraction.my) do
				if command.enable and command.text:find('/godeath {id}') then cmd =  '/' .. command.cmd end
			end
			if MODULE.GoDeath.locate == 'неизвестном' then
				msg('Из города ' .. message_color_hex .. MODULE.GoDeath.city .. ' {ffffff}поступил вызов о пострадавшем ' .. message_color_hex .. sampGetPlayerNickname(MODULE.GoDeath.player_id))
			else
				msg('Из города ' .. message_color_hex .. MODULE.GoDeath.city .. ' (' .. MODULE.GoDeath.locate .. ') {ffffff}поступил вызов о пострадавшем ' .. message_color_hex .. sampGetPlayerNickname(MODULE.GoDeath.player_id))
			end
			msg('Вылечив его, вы получите ' .. price_godeath .. '! Чтобы принять вызов, используйте команду ' .. message_color_hex .. cmd .. ' ' .. MODULE.GoDeath.player_id)
			return false
		end
		if text:find("^Пациент (.+) вызывает врачей .+холл.+этаж") then
			msg('Пациент ' .. text:match("Пациент (.+) вызывает") .. ' вызывает врача в холл больницы!')
			return false
		end
		if settings.mh.heal_in_chat.enable and not MODULE.HealChat.bool then	
			if text:find('^(.+)%[(%d+)%] говорит:{......} (.+)') then
				local nick, id, message = text:match('^(.+)%[(%d+)%] говорит:{......} (.+)')
				heal_handler(nick, id, message)
			elseif text:find('^(.+)%[(%d+)%] кричит: (.+)') then
				local nick, id, message = text:match('^(.+)%[(%d+)%] кричит: (.+)')
				heal_handler(nick, id, message)
			end
		end
	end	

	if isMode('lc') then
		if text:find('^Вы отремонтировали дорожный знак: (.+) Ваша зарплата%: (.+)') then
			local money = text:match('Ваша зарплата%: (.+)')
			msg('За ремонт дорожного знака вы заработали ' .. money)
			return false
		end
		if text:find('^Вы установили дорожный знак: (.+) Ваша зарплата%: (.+)') then
			local money = text:match('Ваша зарплата%: (.+)')
			msg('За установку дорожного знака вы заработали ' .. money)
			return false
		end
		if text:find('^Вы взяли инструменты для ремонта дорожного знака.') then
			msg('Вы взяли инструменты для ремонта дорожного знака.')
			return false
		end
		if text:find('^%[Ошибка%](.+)У игрока уже есть такая лицензия сроком более чем (.+)') then
			local days = text:match('сроком более чем (.+)')
			msg('У игрока уже есть такая лицензия сроком более чем ' .. days)
			sampSendChat('У вас уже есть такая лицензия сроком более чем ' .. days)
			return false
		end
		if text:find('^%[Ошибка%](.+)Вы не можете продавать лицензии на такой срок') then
			msg('Ваш ранг ниже, чем требуется для выдачи данной лицензии!')
			sampSendChat('Я не могу выдать вам данную лицензию, из-за низкой должности.')
			return false
		end
	end	

	if isMode('fd') then
		if text:find("Происшествие(.+)В штате произошел пожар! Ранг опасности (%d) звезды") then
			MODULE.Fires.lvl = text:match('Ранг опасности (%d) звезды')
			msg('В штате новый пожар ' .. MODULE.Fires.lvl .. ' степени опасности!')
			if tonumber(MODULE.Fires.lvl) >= 2 then msg('Действует повышенная выплата за устранение пожара из-за высокого уровня опасности.') end
			sampSendChat('/fires')
			return false
		end
		if text:find("%[Информация%] {ffffff}Вы прибыли на место пожара") then
			MODULE.Fires.isZone = true
			msg('Вы прибыли на место пожара.')
			if settings.fd.doklads.here then sampProcessChatInput('/doklad_fires_here') end
			return false
		end
		if text:find("%[Информация%] {ffffff}Пожарная машина будет зареспавнена через (%d+) минут") then
			msg('Пожарная машина будет зареспавнена через ' .. text:match("через (%d+) минут") .. ' минут!')
			return false
		end
		if MODULE.Fires.isZone then
			if text:find("%[Информация%] {......}Происшествие №(%d+)%: Все очаги возгорания ликвидированы") then
				msg('Все очаги возгорания ликвидированы!')
				return false
			end
			if text:find("%[Информация%] {ffffff}Отнесите пострадавшего в палатку.") then
				msg('Отнесите пострадавшего в палатку.')
				return false
			end
			if text:find("%[Информация%] {ffffff}Отлично! Вы спасли пострадавшего!") then
				msg('Вы спасли пострадавшего!')
				return false
			end
			if text:find("%[Информация%] {ffffff}Вы заработали на происшествие {90EE90}$(.+){FFFFFF}, забрать вознаграждение можно на базе организации") then
				MODULE.Fires.isZone = false
				msg('Пожар устранён, за его ликвидацию вы заработали: ' .. message_color_hex .. '$' .. (text:match('{90EE90}$(.+){FFFFFF}') or 'неизвестно'))
				if settings.fd.doklads.finished then sampProcessChatInput('/doklad_fires_finished') end
				return false
			end
		end
	end

	if isMode('ins') then
		if (text:find('^(.+) подал заявление на страхование имущества.') and color == -1048826369) then
			local nick = text:match('^(.+) подал')
			msg('Игрок ' .. nick .. ' подал заявление на страхование имущества!')
			if settings.ins.notify_new_ticket then play_sound() end
			return false
		end
		if text:find('^Вы заполнили вторую часть документов.') then
			msg('Прохождение мини-игры успешно завершено!')
		end
	end

	if isMode('gov') then
		if text:find('^%[Ошибка%].+Заключенных нет.') then
			MODULE.Zeks.Window[0] = false
			MODULE.Zeks.checker = false
			MODULE.Zeks.updzeks.stop = false
			MODULE.Zeks.updzeks.check = false
		end
	end

	local dev_text, other_dev_colored = format_chat_accounts(color, text, MODULE.mtgAccounts, 'MTGMODS')
	if other_dev_colored and not settings.general.dev_chat_notified then
		settings.general.dev_chat_notified = true
		save_settings()
		play_sound()
		msg('Ого, вы только что увидели сообщение от разработчика хелпера!')
		msg('Эту подсказку со звуком вы больше не увидите, она одноразовая.')
	end

	local vip_text, other_vip_colored = format_chat_accounts(color, dev_text, MODULE.VIP_USERS)
	if not IS_LAUNCHER_EDITION and other_vip_colored and not settings.general.vip_chat_notified then
		settings.general.vip_chat_notified = true
		save_settings()
		play_sound()
		msg('Ого, вы только что увидели сообщение от игрока с VIP-подпиской хелпера!')
		msg('Такие никнеймы и дальше будут выделяться в чате цветом хелпера.')
		msg('Эту подсказку со звуком вы больше не увидите, она одноразовая.')
	end

	return {color, vip_text}
end
function sampev.onSendChat(text)
	if MODULE.DEBUG then
		sampAddChatMessage('[Отправка в чат] {ffffff}Текст ' .. text)
		print('[SendChat] ' .. text)
	end
	local ignore = {
		[")"] = true,
		["))"] = true,
		["("] = true,
		["(("] = true,
		["q"] = true,
		["<3"] = true,
	}
	if ignore[text] then return {text} end
	if settings.general.rp_chat then
		text = text:sub(1, 1):rupper()..text:sub(2, #text) 
		if not text:find('(.+)%.') and not text:find('(.+)%!') and not text:find('(.+)%?') then text = text .. '.' end
	end
	if settings.general.accent_enable then text = modules.player.data.accent .. ' ' .. text end
	if settings.general.mention then text = mention_id_transform(text) end
	return {text}
end
function sampev.onSendCommand(text)
	if MODULE.DEBUG then
		sampAddChatMessage('[Отправка команды] {ffffff}Команда ' .. text)
		print('[SendCommand] CMD ' .. text)
	end
	if isMode('smi') and MODULE.SmiEdit.is_active_ad and text:find('^%/newsredak') then
		msg('Дождитесь отправки предыдущего объявления!')
		play_sound()
		return false
	end
	if settings.general.mention then text = mention_id_transform(text) end
	if settings.general.rp_chat then
		local chats =  {'/g', '/vr', '/fam', '/al', '/s', '/b', '/n', '/r', '/rb', '/f', '/fb', '/j', '/jb', '/m', '/do', '/gd'}
		for _, cmd in ipairs(chats) do
			if text:find('^'.. cmd .. ' ') then
				local cmd_text = text:match('^'.. cmd .. ' (.+)')
				if cmd_text ~= nil then
					cmd_text = cmd_text:sub(1, 1):rupper()..cmd_text:sub(2, #cmd_text)
					text = cmd .. ' ' .. cmd_text
					if not text:find('(.+)%.') and not text:find('(.+)%!') and not text:find('(.+)%?') then text = text .. '.' end
				end
			end
		end
	end
	return {text}
end
function sampev.onShowDialog(dialogid, style, title, button1, button2, text)
	if MODULE.DEBUG then
		sampAddChatMessage('[Показ диалога] {ffffff}ID ' .. dialogid .. ' | Тип ' .. style .. ' | Заголовок ' .. title .. ' | Кнопка 1 ' .. button1 .. ' | Кнопка 2 ' .. button2 .. ' | Текст ' .. text)
		print('[ShowDialog] ID ' .. dialogid .. ' | Style ' .. style .. ' | Title ' .. title .. ' | Btn1 ' .. button1 .. ' | Btn2 ' .. button2 .. ' | Text ' .. text)
	end

	if check_stats and (title:find('Основная статистика') or title:find('Статистика игрока')) then
		local rebuild_fraction_commands = check_stats == 'setup'
		if text:find("Имя") then
			modules.player.data.nick = text:match("{FFFFFF}Имя: {......}(.+) %[%№%d+%] \n{FFFFFF}Пол") or text:match("{ffffff}Имя %(en%.%):%s+{......}([^\n\r]+)")
			modules.player.data.name_surname = text:match("{ffffff}Имя %(рус%.%):%s+{......}([^\n\r]+)") or translate(modules.player.data.nick)
			msg('Ваше имя и фамилия обнаружены: ' .. modules.player.data.name_surname)
        end
		if text:find("Пол:") then
			modules.player.data.sex = text:match("{FFFFFF}Пол: {......}%[(.-)]") or text:match("{ffffff}Пол:%s+{......}([^\n\r]+)")
			msg('Ваш пол обнаружен: ' .. modules.player.data.sex)
		end
		if text:find("Организация:") then
			modules.player.data.fraction = text:match("{FFFFFF}Организация: {......}%[(.-)]") or text:match("{ffffff}Организация:%s+{......}([^\n\r]+)")
			local fraction_data = {
				['Полиция ЛС'] = {'ЛСПД', 'police'}, ['Полиция LS'] = {'ЛСПД', 'police'},
				['Полиция ЛВ'] = {'ЛВПД', 'police'}, ['Полиция LV'] = {'ЛВПД', 'police'},
				['Полиция СФ'] = {'СФПД', 'police'}, ['Полиция SF'] = {'СФПД', 'police'},
				['Полиция ВС'] = {'ВСПД', 'police'}, ['Полиция VC'] = {'ВСПД', 'police'},
				['Областная полиция'] = {'РКШД', 'police'}, ['FBI'] = {'ФБР', 'fbi'}, ['ФБР'] = {'ФБР', 'fbi'},
				['Тюрьма строгого режима LV'] = {'ТСР', 'prison'}, ['Тюрьма строгого режима ЛВ'] = {'ТСР', 'prison'},
				['Армия СФ'] = {'СФа', 'army'}, ['Армия SF'] = {'СФа', 'army'},
				['Армия ЛС'] = {'ЛСа', 'army'}, ['Армия LS'] = {'ЛСа', 'army'},
				['TV студия'] = {'СМИ ЛС', 'smi'},
				['TV студия ЛС'] = {'СМИ ЛС', 'smi'}, ['TV студия LS'] = {'СМИ ЛС', 'smi'},
				['TV студия ЛВ'] = {'СМИ ЛВ', 'smi'}, ['TV студия LV'] = {'СМИ ЛВ', 'smi'},
				['TV студия СФ'] = {'СМИ СФ', 'smi'}, ['TV студия SF'] = {'СМИ СФ', 'smi'},
				['TV студия ВС'] = {'СМИ ВС', 'smi'}, ['TV студия VC'] = {'СМИ ВС', 'smi'},
				['Больница ЛС'] = {'ЛСМЦ', 'hospital'}, ['Больница LS'] = {'ЛСМЦ', 'hospital'},
				['Больница ЛВ'] = {'ЛВМЦ', 'hospital'}, ['Больница LV'] = {'ЛВМЦ', 'hospital'},
				['Больница СФ'] = {'СФМЦ', 'hospital'}, ['Больница SF'] = {'СФМЦ', 'hospital'},
				['Больница ВС'] = {'ВСМЦ', 'hospital'}, ['Больница VC'] = {'ВСМЦ', 'hospital'},
				['Больница Jefferson'] = {'ДМЦ', 'hospital'}, ['Больница Джефферсон'] = {'ДМЦ', 'hospital'},
				['Правительство LS'] = {'Право', 'gov'}, ['Правительство ЛС'] = {'Право', 'gov'},
				['Судья'] = {'Судья', 'judge'},
				['Центр лицензирования'] = {'ГЦЛ', 'lc'},
				['Пожарный департамент'] = {'ПД', 'fd'},
				['Страховая компания'] = {'СТК', 'ins'},
				['Russian Mafia'] = {'RM', 'mafia'},
				['Yakuza'] = {'YKZ', 'mafia'},
				['La Cosa Nostra'] = {'LCN', 'mafia'},
				['Warlock MC'] = {'WMC', 'mafia'},
				['Tierra Robada Bikers'] = {'TRB', 'mafia'},
				['Grove Street'] = {'Грув', 'ghetto'},
				['Los Santos Vagos'] = {'Вагос', 'ghetto'},
				['East Side Ballas'] = {'Баллас', 'ghetto'},
				['Varrios Los Aztecas'] = {'Ацтек', 'ghetto'},
				['The Rifa'] = {'Рифа', 'ghetto'},
				['Night Wolves'] = {'НВ', 'ghetto'},
				-- Rodina
				['ФСБ'] = {'ФСБ', 'fbi'},
				['Армия'] = {'ВС', 'army'},
				['Тюрьма Строгого Режима'] = {'ФСИН', 'prison'},
				['Полиция Южного'] = {'УВД', 'police'},
				['Городская полиция'] = {'ГУВД', 'police'},
				['Больница Южного'] = {'МУСС', 'hospital'},
				['Городская больница'] = {'СМП', 'hospital'},
				['Центр Лицензирования'] = {'МРЭО', 'lc'},
				['Правительство'] = {'ГА', 'gov'},
				['Новостное агенство'] = {'НА', 'smi'},
				['Столичная Мафия'] = {'СТМ', 'mafia'},
				['Южная Мафия'] = {'ЮМ', 'mafia'},
				['Северная Мафия'] = {'СМ', 'mafia'},
			}
			local data = fraction_data[modules.player.data.fraction]
			local old_fraction_type = settings.general.fraction_type
			if data then
				msg('Ваша организация обнаружена, это: '..modules.player.data.fraction)
				modules.player.data.fraction_tag = data[1]
				settings.general.fraction_type = data[2]
				msg('Вашей организации присвоен тег '..modules.player.data.fraction_tag .. ". Но вы можете изменить его.")
				if text:find("Должность:") then
					local rank, rank_number = text:match("{FFFFFF}Должность: {......}(.+)%((%d+)%)(.+)Уровень розыска")
					if not rank or not rank_number then rank, rank_number = text:match("{ffffff}Должность:%s+{......}([^(]+)%((%d+)%)") end
					modules.player.data.fraction_rank = rank
					modules.player.data.fraction_rank_number = tonumber(rank_number)
					msg('Ваша должность обнаружена, это: ' .. modules.player.data.fraction_rank .. " (" .. modules.player.data.fraction_rank_number .. ")")
					if modules.player.data.fraction_rank_number >= 9 then settings.general.auto_uninvite = true end
				end
			else
				settings.general.fraction_type = 'none'
				modules.player.data.fraction_tag = "ЖДЛС"
				modules.player.data.fraction_rank = "Бомж"
				modules.player.data.fraction_rank_number = 1
				msg('Не удалось получить вашу организацию и должность!')
				msg('Присвоил вам режим без организации (ЖДЛС - Бомж - 1).')
				msg('Если вы действительно состоите в организации - перенастройте хелпер вручную.')
			end
			if old_fraction_type ~= settings.general.fraction_type then
				rebuild_fraction_commands = true
				if old_fraction_type ~= '' and old_fraction_type ~= 'none' then
					msg('Вы теперь в другой фракции, поэтому удаляю команды ' .. old_fraction_type:rupper())
				end
			end
		end
		if rebuild_fraction_commands then reset_fraction_commands() end
		import_fraction_data(settings.general.fraction_type)
		import_server_weapons()
		save_settings()
		save_module('player')
		save_module('departament')
		sampSendDialogResponse(dialogid, 0, 0, 0)
		reload_script = true
		thisScript():reload()
		return false
	end

	if MODULE.Members.info.check and (title:find('(.+)%(В сети: (%d+)%)') or title:find('В сети всего .+ чле.+организации')) then
        local count = 0
        local next_page = false
        local next_page_i = 0
		MODULE.Members.info.fraction = string.match(title, '(.+)%(В сети')
		if MODULE.Members.info.fraction then
			MODULE.Members.info.fraction = string.gsub(MODULE.Members.info.fraction, '{(.+)}', '')
		else
			MODULE.Members.info.fraction = modules.player.data.fraction -- rodina
		end
        for line in text:gmatch('[^\r\n]+') do
            count = count + 1
            if not line:find('страница') and (not line:find('Ник') or not line:find('Имя')) then
				local optional_info = ''
				if line:find('{......}%(Вы%)') then
					line = line:gsub("{......}%(Вы%)", "")
					optional_info = '(Вы)'
				end
				if line:find(' %/ В деморгане') then
					line = line:gsub(" %/ В деморгане", "")
					optional_info = optional_info .. ' (JAIL)'
				end
				if line:find(' %/ MUTED') then
					line = line:gsub(" %/ MUTED", "")
					optional_info = optional_info .. ' (MUTE)'
				end
				if optional_info == '' then optional_info = '-' end
				if line:find('{......}%(%d+.+%)') then
					local color, nickname, id, rank, rank_number, color2, rank_time, warns, afk = string.match(line, "{(%x%x%x%x%x%x)}([%w_]+)%((%d+)%)%s*([^%(]+)%((%d+)%)%s*{(%x%x%x%x%x%x)}%(([^%)]+)%)%s*{FFFFFF}(%d+)%s*%[%d+%]%s*/%s*(%d+)%s*%d+ шт")
					if color ~= nil and nickname ~= nil and id ~= nil and rank ~= nil and rank_number ~= nil and warns ~= nil and afk ~= nil then
						if rank_time then rank_number = rank_number .. ') (' .. rank_time end
						table.insert(MODULE.Members.new, { nick = nickname, id = id, rank = rank, rank_number = rank_number, warns = warns, afk = afk, working = (color:find('90EE90')), info = optional_info})
					else
						color, nickname, id, rank, rank_number, color2, rank_time, warns, afk = string.match(line, "{(%x%x%x%x%x%x)}(%[.+%] [%w_]+)%((%d+)%)%s*([^%(]+)%((%d+)%)%s*{(%x%x%x%x%x%x)}%(([^%)]+)%)%s*{FFFFFF}(%d+)%s*%[%d+%]%s*/%s*(%d+)%s*%d+ шт")
						if color ~= nil and nickname ~= nil and id ~= nil and rank ~= nil and rank_number ~= nil and warns ~= nil and afk ~= nil then
							if rank_time then rank_number = rank_number .. ') (' .. rank_time end
							table.insert(MODULE.Members.new, { nick = nickname, id = id, rank = rank, rank_number = rank_number, warns = warns, afk = afk, working = (color:find('90EE90')), info = optional_info})
						end
					end
				else
					local color, nickname, id, rank, rank_number, rank_time, warns, afk = string.match(line, "{(%x%x%x%x%x%x)}%s*([^%(]+)%((%d+)%)%s*([^%(]+)%((%d+)%)%s*([^{}]+){FFFFFF}%s*(%d+)%s*%[%d+%]%s*/%s*(%d+)%s*%d+ шт")
					if color ~= nil and nickname ~= nil and id ~= nil and rank ~= nil and rank_number ~= nil and warns ~= nil and afk ~= nil then
						table.insert(MODULE.Members.new, { nick = nickname, id = id, rank = rank, rank_number = rank_number, warns = warns, afk = afk, working = (color:find('90EE90')), info = optional_info})
					end
				end
				if not rank or not nickname then -- rodina
					local nickname, id, rank, rank_number, warns = line:match("(.+)%((%d+)%)%s+(.+)%((%d+)%).+(%d) / 3")
					if nickname and id and rank and rank_number and warns then
						table.insert(MODULE.Members.new, { nick = nickname, id = id, rank = rank, rank_number = rank_number, warns = warns, afk = 0, working = true, info = optional_info})
					end
				end
            end
            if line:match('Следующая страница') then
                next_page = true
                next_page_i = count - 2
            end
        end
        if next_page then
            sampSendDialogResponse(dialogid, 1, next_page_i, 0)
            next_page = false
            next_pagei = 0
		elseif #MODULE.Members.new ~= 0 then
            sampSendDialogResponse(dialogid, 0, 0, 0)
			MODULE.Members.all = MODULE.Members.new
			local should_open = MODULE.Members.info.open_pending or MODULE.Members.Window[0]
			MODULE.Members.info.open_pending = false
			MODULE.Members.info.check = false
			MODULE.Members.upd.last_time = os.time()
			MODULE.Members.upd.check = true
			if not IS_LAUNCHER_EDITION and not settings.vip.auto_update_members then msg('Вы можете включить автообновление списка /mb /helper - Ассистент') end
			if should_open and not MODULE.Premium.open_pending then MODULE.Members.Window[0] = true end
		else
			sampSendDialogResponse(dialogid, 0, 0, 0)
			msg('Список сотрудников пуст!')
			MODULE.Members.all = MODULE.Members.new
			MODULE.Members.info.open_pending = false
			MODULE.Members.info.check = false
			MODULE.Members.upd.last_time = os.time()
			MODULE.Members.upd.check = true
        end
		if not MODULE.Members.info.check then
			MODULE.Premium.members_loaded = true
			if MODULE.Premium.open_pending then
				MODULE.Premium.open_pending = false
				MODULE.Premium.Window[0] = modules.player.data.fraction_rank_number >= 9 and not isMode('none')
			end
		end
        return false
    end

	if modules.player.data.fraction_rank_number >= 9 then
		if title:find('Выберите ранг для (.+)') and text:find('вакансий') then
			sampSendDialogResponse(dialogid, 1, 0, 0)
			return false
		end
		if MODULE.LeadTools.spawncar and text:find('транспорта') then
			local count = 0
			for line in text:gmatch('[^\r\n]+') do
				if line:find('Спавн транспорта') then
					sampSendDialogResponse(dialogid, 1, count, 0)
					if isMode('mafia') or isMode('ghetto') then
						sampSendDialogResponse(dialogid, 1, count + 1, 0)
					end	
					MODULE.LeadTools.spawncar = false
					return false
				else
					count = count + 1
				end
			end
		end
		if MODULE.LeadTools.vc_vize.bool then
			if text:find('Управление разрешениями на командировку в Vice City') then
				local count = 0
				for line in text:gmatch('[^\r\n]+') do
					if line:find('Управление разрешениями на командировку в Vice City') then
						sampSendDialogResponse(dialogid, 1, count, 0)
						return false 
					else
						count = count + 1
					end
				end
			end
			if title:find('Выдача разрешений на поездки Vice City') then
				MODULE.LeadTools.vc_vize.bool = false
				sampSendDialogResponse(dialogid, 1, 0, tostring(MODULE.LeadTools.vc_vize.player_id))
				sampSendChat("/r Сотруднику "..translate(sampGetPlayerNickname(tonumber(MODULE.LeadTools.vc_vize.player_id))).." выдана виза Vice City!")
				return false 
			end	
			if title:find('Забрать разрешение на поездки Vice City') then
				MODULE.LeadTools.vc_vize.bool = false
				sampSendChat("/r У сотрудника "..translate(sampGetPlayerNickname(tonumber(MODULE.LeadTools.vc_vize.player_id))).." была изъята виза Vice City!")
				sampSendDialogResponse(dialogid, 1, 0, tostring(sampGetPlayerNickname(MODULE.LeadTools.vc_vize.player_id)))
				return false 
			end
		end
		if MODULE.LeadTools.platoon.check then
			if text:find('Назначить взвод игроку') and text:find('Участники взвода') then
				sampSendDialogResponse(dialogid, 1, 3, 0)
				return false 
			end
			if text:find('{FFFFFF}Введите {FB8654}ID{FFFFFF} игрока, которого хотите назначить') then
				sampSendDialogResponse(dialogid, 1, 0, MODULE.LeadTools.platoon.player_id)
				MODULE.LeadTools.platoon.check = false
				return false 
			end
		end
		local cleaner = MODULE.LeadTools.cleaner
		if cleaner.uninvite then
			if text:find('Управление членами организации') then
				sampSendDialogResponse(dialogid, 1, 1, 0)
				return false
			end
			if text:find('Игроки онлайн') and text:find("Игроки оффлайн") then
				cleaner.awaiting_page = true
				sampSendDialogResponse(dialogid, 1, 1, 0)
				return false
			end
			local offline_page = title:find('Увольнение %(оффлайн%)')
			local empty_page = cleaner.awaiting_page and text:find('В этой организации никто не состоит!', 1, true)
			if offline_page and not empty_page then
				local counter = -1
				for line in text:gmatch('([^\n\r]+)') do
					counter = counter + 1
					if line:find("{FFFFFF}(.+)%s+(%d+) дней") then
						local nick, days = line:match("{FFFFFF}(.+)%s+(%d+) дней")
						local sell_rank = line:match('%[%d%] %(%d')
						if days and tonumber(days) >= tonumber(cleaner.day_afk) then
							if sell_rank then
								msg('Игрок ' .. message_color_hex .. nick .. ' {ffffff}имеет покупной ранг, поэтому не увольняю его.')
							else
								table.insert(cleaner.players_to_kick, {nickname = nick, day = days})
							end
						end
					elseif line:find('{B0E73A}Вперед') then
						cleaner.awaiting_page = true
						sampSendDialogResponse(dialogid, 1, counter - 1, "")
						return false
					end
				end
			end
			if offline_page or empty_page then
				cleaner.awaiting_page = false
				sampSendDialogResponse(dialogid, empty_page and 1 or 2, 0, 0)
				if #cleaner.players_to_kick > 0 then
					msg('Найдено ' .. #cleaner.players_to_kick .. ' игроков, которые ' .. cleaner.day_afk .. " дней не в сети!")
					lua_thread.create(function()
						for index, value in ipairs(cleaner.players_to_kick) do
							cleaner.reason_day = tonumber(value.day)
							cleaner.awaiting_confirmation = true
							sampSendChat('/uninviteoff ' .. value.nickname)
							printStringNow(index .. '/' .. #cleaner.players_to_kick, 2000)
							local waited = 0
							while cleaner.awaiting_confirmation and waited < 10000 do
								wait(50)
								waited = waited + 50
							end
							if cleaner.awaiting_confirmation then
								cleaner.uninvite = false
								cleaner.confirmation_timed_out = true
								msg('Не дождались диалога подтверждения увольнения. Обработка оставшихся игроков остановлена.')
								return
							end
							wait(2000)
						end
						cleaner.uninvite = false
						cleaner.reason_day = 0
					end)
				else
					msg('Нет игроков, которые ' .. cleaner.day_afk .. " дней не в сети!")
					cleaner.uninvite = false
					cleaner.reason_day = 0
					cleaner.awaiting_confirmation = false
					cleaner.players_to_kick = {}
				end
				return false
			end
		end
		if text:find("Укажите причину(.+)увольнения(.+)игрока из фракции") then
			if cleaner.confirmation_timed_out then
				sampSendDialogResponse(dialogid, 2, 0, 0)
				cleaner.confirmation_timed_out = false
				cleaner.awaiting_confirmation = false
				cleaner.reason_day = 0
				return false
			end
			if cleaner.uninvite and cleaner.awaiting_confirmation and cleaner.reason_day >= 1 then
				sampSendDialogResponse(dialogid, 1,  0, 'Пропал из штата (' .. cleaner.reason_day .. ' дней не в игре)')
				cleaner.awaiting_confirmation = false
				cleaner.reason_day = 0
				return false
			end
		end
		if MODULE.LeadTools.sell_rank.checker then
			if text:find('Продать ранг') then
				local count = 0
				for line in text:gmatch('[^\r\n]+') do
					if line:find('Продать ранг') then sampSendDialogResponse(dialogid, 1, count, 0) else count = count + 1 end
				end
				return false
			elseif (title:find('Выбор игрока') and text:find(MODULE.LeadTools.sell_rank.player_id)) then
				local count = 0
				for line in text:gmatch('[^\r\n]+') do
					if line:find('%f[%d]' .. tostring(MODULE.LeadTools.sell_rank.player_id) .. '%f[%D]') then
						sampSendDialogResponse(dialogid, 1, count-1, 0)
					else
						count = count + 1
					end
				end
				MODULE.LeadTools.sell_rank.checker = false
				return false
			end
		end
	end

	if isMode('gov') then
		if settings.gov.anti_trivoga and (text:find('Вы действительно хотите вызвать сотрудников полиции?') or text:find('Вы действительно хотите {FFA11C}вызвать{FFFFFF} полицию?')) then
			msg('Тревожная кнопка отключена. Для включения используйте /helper - Ассистент')
			sampSendDialogResponse(dialogid, 2, 0, 0)
			return false
		end
		if MODULE.Zeks.checker and title:find("нные под стражу") then
			for line in text:gmatch('[^\r\n]+') do
				local clean_line = line:gsub('{........}', ''):gsub('{......}', ''):gsub('{(...)}', '')
				local nick, id, time, kpz, adv = clean_line:match('([%w_]+)%((%d+)%)\t(%d+).-\t(.-)\t(.-)$')
				if nick and id and time and kpz and kpz ~= "Неизвестно" and adv then
					if adv == 'В ожидании адвоката' then adv = '-' else adv = adv:gsub('Адвокат:', '')  end
					
					table.insert(MODULE.Zeks.new, {nick = nick, id = id, time = time, kpz = kpz, adv = adv})
				end
			end
			MODULE.Zeks.checker = false
			if #MODULE.Zeks.new == 0 then
				MODULE.Zeks.all = MODULE.Zeks.new
				MODULE.Zeks.open_pending = false
				msg('Сейчас на сервере нет заключенных игроков!')
			else
				msg('Сканирование /zeks окончено! Найдено заключенных игроков: ' .. message_color_hex .. #MODULE.Zeks.new)
				MODULE.Zeks.all = MODULE.Zeks.new
				local should_open = MODULE.Zeks.open_pending or MODULE.Zeks.Window[0]
				MODULE.Zeks.open_pending = false
				MODULE.Zeks.updzeks.stop = false
				MODULE.Zeks.updzeks.time = 0
				MODULE.Zeks.updzeks.last_time = os.time()
				MODULE.Zeks.updzeks.check = true
				if should_open then MODULE.Zeks.Window[0] = true end
			end
			sampSendDialogResponse(dialogid, 1, 0, 0)
			return false
		end
	end


	
	if isMode('police') or isMode('fbi') then
		if text:find('Ник') and text:find('Уровень розыска') and text:find('Расстояние') and MODULE.Wanted.checker then
			local text = string.gsub(text, '%{......}', '')
			text = string.gsub(text, 'Ник%s+Уровень розыска%s+Расстояние\n', '')
			for line in string.gmatch(text, '[^\n]+') do
				local nick, id, lvl, dist = string.match(line, '(%w+_%w+)%((%d+)%)%s+(%d) уровень%s+%[(.+)%]')
				if nick and id and lvl and dist then
					if dist:find('в интерьере') then dist = 'В инте' end
					table.insert(MODULE.Wanted.new, {nick = nick, id = id, lvl = lvl, dist = dist})
				end
			end
			sampSendDialogResponse(dialogid, 0, 0, 0)
			return false
		end
	end
	
	if isMode('hospital') then
		if text:find("Проверьте и подтвердите данные перед выдачей мед карты") or text:find('Вы собираетесь предложить купить медкарту') then
			msg('Ожидайте, пока игрок подтвердит получение медкарты')
			sampSendDialogResponse(dialogid, 1, 0, 0)
			return false
		end
		-- rodina
		if title:find('Выберите медкарту') and text:find('Не определен') and text:find('Наблюдаются отклонения') then
			sampSendDialogResponse(dialogid, 1, MODULE.Binder.tag.get_medcard_status(), 0)
			return false
		end
		if title:find('Выбор длительности') and text:find('Выберите количество дней на которое будет') then
			local days = {[0] = '7', [1] = '14', [2] = '30', [3] = '60'}
			local day = days[MODULE.Binder.tag.get_medcard_days()]
			sampSendDialogResponse(dialogid, 1, 0, day)
			return false
		end
		if title:find('Выбор стоимости') and text:find('Выберите сумму.+Введите сумму') then
			sampSendDialogResponse(dialogid, 1, 0, MODULE.Binder.tag.get_medcard_price())
			return false
		end
	end

	if isMode('smi') then
		if MODULE.SmiEdit.skip_dialog then
			sampSendDialogResponse(dialogid, 0, 0, 0)
			MODULE.SmiEdit.skip_dialog = false
			sampSendChat('/newsredak')
			return false
		end
		if title:find('Редактирование') and text:find('Объявление от') and text:find('Сообщение') then
			MODULE.SmiEdit.is_active_ad = true
			set_cursor_input_text(MODULE.SmiEdit.input_edit_text, ffi.string(MODULE.SmiEdit.input_edit_text))
			MODULE.SmiEdit.ad_dialog_id = dialogid
			MODULE.SmiEdit.ad_from = ''
			for line in text:gmatch("[^\n]+") do
				if line:find('^{FFFFFF}Объявление от {FFD700}маркетолога (.+) %(бизнес') then
					MODULE.SmiEdit.ad_from = line:match('{FFFFFF}Объявление от {FFD700}маркетолога (.+) %(бизнес')
				elseif line:find('^{FFFFFF}Объявление от {FFD700}руководства страховой компании (.+),') then
					MODULE.SmiEdit.ad_from = line:match('{FFFFFF}Объявление от {FFD700}руководства страховой компании (.+),')
				elseif line:find('^{FFFFFF}Объявление от {FFD700}(.+),') then
					MODULE.SmiEdit.ad_from = line:match('{FFFFFF}Объявление от {FFD700}(.+),')
				end
				if line:find('{FFFFFF}Сообщение:%s+{33AA33}(.+)') then
					MODULE.SmiEdit.ad_message = line:match('{FFFFFF}Сообщение:%s+{33AA33}(.+)')
				elseif line:find('Сообщение%:.+{33AA33}(.+){FFFFFF}') then -- rodina
					MODULE.SmiEdit.ad_message = line:match('Сообщение%:.+{33AA33}(.+){FFFFFF}')
				end
			end
			MODULE.SmiEdit.ad_from_id = sampGetPlayerIdByNickname(MODULE.SmiEdit.ad_from)
			MODULE.SmiEdit.Window[0] = true
			return false
		end
		if (title:find('Редактирование') and text:find('обычных') and text:find('автоматических')) then
			if MODULE.SmiEdit.is_active_auto_ad then
				sampSendDialogResponse(dialogid, 2, 0, 0)
				MODULE.SmiEdit.is_active_auto_ad = false
			else
				sampSendDialogResponse(dialogid, 1, 0, 0)
			end
			return false
		end
		if title:find('Редакция') or title:find('Выберите об.явление%:') then
			if text:find('На данный момент сообщений нет') then
				sampSendDialogResponse(dialogid, 1, 0, 0)
				msg('На данный момент нет объявлений для редактирования!')
				return false
			else
			end
		end 
		if title:find('Операции с об.явлением') and button1:find('Изменить') then -- rodina
			sampSendDialogResponse(dialogid, 1, 0, 0)
			return false
		end
	end
	
	if isMode('lc') then
		if title:find("Дорожные знаки") and (title:find("Los Santos") or title:find("San Fierro") or title:find("Las Venturas") or title:find("Lav Venturas")) and settings.lc.auto_find_clorest_znak then
			-- за основу взято https://www.blast.hk/threads/231943/ by безликий
			local count = 0
			local znaks = {}
			for line in text:gmatch('[^\r\n]+') do
				count = count + 1
				if not line:find('Название знака') and not line:find('Установлен') then
					line = string.gsub(line, "%%", "")
					line = string.gsub(line, "{[0-9a-fA-F]+}", "")
					local num, name, dist, damage, status = string.match(line, '%[(%d+)%] ([^\t]+)\t([0-9%.]+)..м\t(%d*)\t(.*)')
					if name == nil then
						num, name, dist, status = string.match(line, '%[(%d+)%] ([^\t]+)\t([0-9%.]+)..м\t.*\t(.*)')
						damage = 100
					end
					table.insert(znaks, {number = num, name = name, distance = dist, health = damage, status = status})
				end
			end
			local min_dist = 999999
			local nearest = nil
			for i, znak in ipairs(znaks) do
				local dist = tonumber(znak.distance)
				if dist and dist < min_dist then
					min_dist = dist
					nearest = znak
				end
			end
			if not nearest then
				msg("В данном городе все дорожные знаки в норме!")
				sampSendDialogResponse(dialogid, 0, 0, "")
			else
				msg("Ближайший к вам знак " .. message_color_hex .. "№" .. nearest.number .. " {ffffff}(дистанция " .. message_color_hex .. nearest.distance .. "м{ffffff}, статус " .. message_color_hex .. nearest.status .. "{ffffff})")
				sampSendDialogResponse(dialogid, 1, nearest.number-1, "")
			end
			return false
		end
	end
	
	if isMode('fd') then
		if title:find('Список происшествий') then
			if text:find('В данный момент все спокойно') then
				msg('В данный момент пожаров нет, можете отдыхать')
				sampSendDialogResponse(dialogid, 1, 0, 0)
				return false
			else
			-- 	MODULE.Fires.dialogId = dialogid
			-- 	MODULE.Fires.isDialog = true
				MODULE.Fires.locations = text:match('Осталось времени\n(.+)') .. '\n'
			-- 	sampShowDialog(999, title, text, button1, button2, style)
			end
		end
	end

	if isMode('ins') then
		if settings.ins.anti_trivoga and (text:find('Вы действительно хотите вызвать сотрудников полиции?') or text:find('Вы действительно хотите {FFA11C}вызвать{FFFFFF} полицию?')) then
			msg('Тревожная кнопка отключена. Для включения используйте /helper - Ассистент')
			sampSendDialogResponse(dialogid, 2, 0, 0)
			return false
		end
		if title:find('Заявки на страхование') then
			if text:find('На данный момент нет заявок на страхование') then
				msg('На данный момент нет заявок на страхование!')
				sampSendDialogResponse(dialogid, 1, 0, 0)
				return false
			end
		end
	end

	if isMode('mafia') and settings.mafia.finkovozka.enable then
		if title:find('Доход бизнесов', 1, true) then
			if not MODULE.Finkovoz.Window[0] then MODULE.Finkovoz.scan_requested = true end
			MODULE.Finkovoz.Window[0] = true
			sampSendDialogResponse(dialogid, 0, 0, '')
			return false
		end
		if text:find('В грузовике теперь:', 1, true) then
			local clean = text:gsub('{%x%x%x%x%x%x}', '')
			local amount = clean:match('В грузовике теперь:%s*[^%d/\r\n]*(%d[%d., ]*)/')
			if amount then
				local digits = amount:gsub('%D', '')
				MODULE.Finkovoz.cargo = tonumber(digits)
			end
		end
		if text:find('Вы успешно разгрузили', 1, true) and text:find('в общак вашей организации', 1, true) then
			MODULE.Finkovoz.cargo = 0
		end
		if title:find('Меню сражений') and MODULE.Finkovoz.scan then
			MODULE.Finkovoz.scan = false
			sampSendDialogResponse(dialogid, 0, 0, '')
			return false
		end
		if title:find('Бизнесов под крышей', 1, true) and MODULE.Finkovoz.scan then
			local clean = text:gsub('{%x%x%x%x%x%x}', '')
			local header = clean:match('^[^\r\n]+') or ''
			local profit_column, column = nil, 0
			for label in (header .. '\t'):gmatch('([^\t]*)\t') do
				column = column + 1
				if label:find('Прибыль', 1, true) or label:find('Доход', 1, true) or label:find('Баланс', 1, true) then
					profit_column = column
					break
				end
			end
			local index, next_row = -2, nil
			local found_balances = profit_column ~= nil
			for line in clean:gmatch('[^\r\n]+') do
				index = index + 1
				if index >= 0 and line:find('Следующая страница', 1, true) then
					next_row = index
				elseif index >= 0 and line:find('\t', 1, true) then
					local cells = {}
					for cell in (line .. '\t'):gmatch('([^\t]*)\t') do cells[#cells + 1] = cell end
					local label, cash = cells[1], cells[profit_column or 3]
					if cash and (profit_column or cash:find(':CASH:', 1, true) or cash:find('$', 1, true)) then
						found_balances = true
						local name, id = label:match('^%s*(.-)%s*%((%d+)%)%s*$')
						if not id then id, name = label:match('^%s*%[(%d+)%]%s*(.-)%s*$') end
						local number = cash:match('^[^%d]*(%d[%d.,%s]*)')
						local digits = number and number:gsub('%D', '')
						local profit = tonumber(digits)
						local business_id = tonumber(id)
						if business_id and profit then
							MODULE.Finkovoz.scan.rows[business_id] = {id = business_id, name = name, profit = profit}
						end
					end
				end
			end

			if found_balances then
				if next_row then
					sampSendDialogResponse(dialogid, 1, next_row, '')
					return false
				end

				local rows, total = {}, 0
				for _, row in pairs(MODULE.Finkovoz.scan.rows) do
					rows[#rows + 1] = row
					total = total + row.profit
				end
				table.sort(rows, function(a, b)
					if a.profit == b.profit then return a.id < b.id end
					return a.profit > b.profit
				end)
				MODULE.Finkovoz.income = rows
				MODULE.Finkovoz.summary = u8(('Доступно %d бизнесов на общую сумму $%s'):format(#rows, MODULE.Finkovoz.format_amount(total)))
				MODULE.Finkovoz.candidates, MODULE.Finkovoz.display = nil, nil
				sampSendDialogResponse(dialogid, 0, 0, '')
				return false
			end
		end
	end

end
function sampev.onCreate3DText(id, color, position, distance, testLOS, attachedPlayerId, attachedVehicleId, text_3d)
	if text_3d and ((isMode('gov') and settings.gov.anti_trivoga) or (isMode('ins') and settings.ins.anti_trivoga)) then
		if text_3d:find('Тревожная кнопка') or text_3d:find('Кнопка для вызова полиции') then
			msg('Тревожная кнопка удалена из интерьера, поскольку вы отключили её.')
			return false
		end	
	end
end
function sampev.onSendAimSync()
	if MODULE.CamHack.active then return false end
end
function sampev.onPlayerChatBubble(playerid, color, distance, duration, message)
	if MODULE.DEBUG then
		sampAddChatMessage('[Чат над игроком] {ffffff}ID ' .. playerid .. ' | Цвет ' .. color .. ' | Расстояние ' .. distance .. ' | Длительность ' .. duration .. ' | Сообщение ' .. message)
		print('[ChatBubble] {ffffff}ID ' .. playerid .. ' | Color ' .. color .. ' | Dist ' .. distance .. ' | Duration ' .. duration .. ' | MSG ' .. message)
	end
	if (isMode('police') or isMode('fbi') or isMode('prison')) and settings.mj.anti_screpki then
		if message:find("(.+) достал скрепки для взлома наручников") then
			local nick = message:match(' (.+) достал скрепки для взлома наручников')
			local id = sampGetPlayerIdByNickname(nick)
			msg('Внимание! ' .. nick .. '[' .. id .. '] использует скрепки и начинает взламывать наручники!')
			play_sound()
			local result, handle = sampGetCharHandleBySampPlayerId(id)
			if result then
				msg('Используйте команду /bot ' .. id .. ' рядом с игроком ' .. nick .. '.')
			end
		end
	end
	if MODULE.CamHack.active and modules.camhack.data.general.chat_bubble then return {playerid, color, 9999, duration, message} end
end
function sampev.onTogglePlayerControllable(controllable)
  	if MODULE.CruiseControl.active and not controllable then
		MODULE.CruiseControl.active = false
		clearCharTasks(PLAYER_PED)
		if isCharInAnyCar(PLAYER_PED) then taskWarpCharIntoCarAsDriver(PLAYER_PED, storeCarCharIsInNoSave(PLAYER_PED)) end
  	end
end
addEventHandler('onSendPacket', function(id, bs, priority, reliability, orderingChannel)
	if id == 220 then
		local idd = raknetBitStreamReadInt8(bs)
		local packettype = raknetBitStreamReadInt8(bs)
		if IS_MOBILE then
			local subtype = raknetBitStreamReadInt8(bs)
			if packettype == 66 or packettype == 63 then
				if MODULE.DEBUG then
					local unr = raknetBitStreamGetNumberOfUnreadBits(bs)
					local unrs = {}
					for i = 1, 8, 1 do table.insert(unrs, raknetBitStreamReadInt8(bs)) end
					print('[SendPacket] 220 ' .. packettype .. ' ' .. subtype .. ' | Unread bits ' .. unr .. ' : ' .. table.concat(unrs, ' '))
					sampAddChatMessage('[Отправка пакета] 220 ' .. packettype .. ' ' .. subtype .. ' | Непрочитанные биты ' .. unr .. ' : ' .. table.concat(unrs, ' '))
				end
				if settings.general.scoreboard and packettype == 66 and subtype == 56 then
					MODULE.Scoreboard.Window[0] = not MODULE.Scoreboard.Window[0]
					return false
				end
			end
		else
			local strlen = raknetBitStreamReadInt16(bs)
			local str = raknetBitStreamReadString(bs, strlen)
			if packettype ~= 0 and packettype ~= 1 and #str > 2 then
				if MODULE.DEBUG then
					sampAddChatMessage('[Отправка пакета] {ffffff}' .. str)
					print("[SendPacket] " .. str)
				end
			end
		end
	end
end)
addEventHandler('onReceivePacket', function(id, bs)
	if id == 220 then
		local id = raknetBitStreamReadInt8(bs)
        local cmd = raknetBitStreamReadInt8(bs)
		-- if MODULE.DEBUG then
			-- local function dumpFullBitStream(bs)
			-- 	local bitsLeft = raknetBitStreamGetNumberOfUnreadBits(bs)
			-- 	if not bitsLeft then
			-- 		print("dumpFullBitStream: raknetBitStreamGetNumberOfUnreadBits ошибка!")
			-- 		return
			-- 	end
			-- 	local bytesLeft = math.floor(bitsLeft / 8)
			-- 	if bytesLeft == 0 then
			-- 		print("dumpFullBitStream: нету доступных байтов для чтения")
			-- 		return
			-- 	end
			-- 	local bytes = {}
			-- 	for i = 1, bytesLeft do
			-- 		bytes[i] = raknetBitStreamReadInt8(bs)
			-- 	end
			-- 	local hexStrParts = {}
			-- 	for i, b in ipairs(bytes) do
			-- 		hexStrParts[i] = string.format("%02X", b)
			-- 	end
			-- 	return(table.concat(hexStrParts, " "))
			-- end
			-- local dump = dumpFullBitStream(bs)
			-- sampAddChatMessage('[Получение пакета] {ffffff}' .. dump)
			-- print("[ReceivePacket] " .. dump)
		-- end
		if cmd == 153 then
            local carId = raknetBitStreamReadInt16(bs)
            raknetBitStreamIgnoreBits(bs, 8)
            local numberlen = raknetBitStreamReadInt8(bs)
            local plate_number = raknetBitStreamReadString(bs, numberlen)
            local typelen = raknetBitStreamReadInt8(bs)
            local numType = raknetBitStreamReadString(bs, typelen)
            modules.vehicles.cache[carId] = {
                carID = carId or 0,
                number = plate_number or "",
                region = numType or "",
            }
        end
		if IS_MOBILE then 
			if cmd == 84 then
				local unk1 = raknetBitStreamReadInt8(bs)
				local unk2 = raknetBitStreamReadInt8(bs)
				local len = raknetBitStreamReadInt16(bs)
				local encoded = raknetBitStreamReadInt8(bs)
				local string = encoded == 0 and raknetBitStreamReadString(bs, len) or raknetBitStreamDecodeString(bs, len + encoded)
				if MODULE.DEBUG then
					sampAddChatMessage('[Получение пакета] {ffffff}' .. string)
					print("[ReceivePacket] " .. string)
				end
			end
		else
			if cmd == 17 then
				raknetBitStreamIgnoreBits(bs, 32)
				local length = raknetBitStreamReadInt16(bs)
				local encoded = raknetBitStreamReadInt8(bs)
				local cmd = (encoded ~= 0) and raknetBitStreamDecodeString(bs, length + encoded) or raknetBitStreamReadString(bs, length)
				
				if MODULE.DEBUG then
					sampAddChatMessage('[Получение пакета] {ffffff}' .. cmd)
					print("[ReceivePacket] " .. cmd)
				end

				if (cmd:find('findGame') and cmd:find(' документов","Найдите ')) then
					if ((not isMode('ins')) or (isMode('ins') and settings.ins.hint_in_sort)) then
						local find = cmd:match('%[.+%[(.+)%]%]')
						local nums = {}
						for n in find:gmatch("%d+") do table.insert(nums, tonumber(n)) end
						table.sort(nums)
						for i = 1, #nums do nums[i] = nums[i] + 1 end
						local result = table.concat(nums, ", ")
						msg("Правильные конверты: " .. result .. ". Считать их нужно слева направо")
						sampShowDialog(897124, 'Arizona Helper - Ассистент', "Правильные конверты: " .. result .. ".\nСчитать их нужно слева направо", '{009EFF}Закрыть', '', 0)
					end
				end
			end
		end
	end
end)
addEventHandler('onReceiveRpc', function(id, bs)
	if id == 123 then
        local carId = raknetBitStreamReadInt16(bs)
        local numLen = raknetBitStreamReadInt8(bs)
		local plate_number = raknetBitStreamReadString(bs, numLen)
		modules.vehicles.cache[carId] = {
			carID = carId or 0,
			number = plate_number or "",
			type = "ARZ"
		}
	end
end)
--------------------------------------------- INIT GUI ---------------------------------------------
imgui.OnInitialize(function()
	imgui.GetIO().IniFilename = nil
	imgui.GetIO().Fonts:Clear()

	local glyph_ranges = imgui.GetIO().Fonts:GetGlyphRangesCyrillic()
	if IS_MOBILE then
		MODULE.FONT = imgui.GetIO().Fonts:AddFontFromFileTTF(worked_dir .. '/lib/mimgui/trebucbd.ttf', 14 * settings.ui.dpi, _, glyph_ranges)
	else
		MODULE.FONT = imgui.GetIO().Fonts:AddFontFromFileTTF(getFolderPath(0x14)..'\\trebucbd.ttf', 14 * settings.ui.dpi, _, glyph_ranges)
	end

	fa.Init(14 * settings.ui.dpi)
	for key, value in pairs(fa) do if key ~= 'Init' then table.insert(MODULE.Icons.keys, key) end end
	table.sort(MODULE.Icons.keys)

	if settings.ui.theme == 0 and monet_ok then
		apply_moonmonet_theme()
	elseif settings.ui.theme == 1 then
		apply_dark_theme()
	elseif settings.ui.theme == 2 then
		apply_white_theme()
	end

	imgui.GetIO().ConfigFlags = imgui.ConfigFlags.NoMouseCursorChange

	function TextEditCallback(data)
		local state = get_cursor_input_state(data.UserData)
		if not state then return 0 end
		if state.pending then
			local current = ffi.string(data.Buf, data.BufTextLen)
			local cursor, first, last = data.CursorPos, data.SelectionStart, data.SelectionEnd
			if (state.sync_text or current == state.text) and not imgui.IsMouseClicked(0) then
				cursor, first, last = state.cursor, state.selection_start, state.selection_end
			end
			-- Active InputText keeps a private copy of the text buffer.
			if state.sync_text and current ~= state.text then
				data:DeleteChars(0, data.BufTextLen)
				data:InsertChars(0, state.text)
			end
			local text = ffi.string(data.Buf, data.BufTextLen)
			data.CursorPos = clamp_input_cursor(text, cursor)
			data.SelectionStart = clamp_input_cursor(text, first)
			data.SelectionEnd = clamp_input_cursor(text, last)
			state.pending = false
			state.sync_text = false
		end
		state.text = ffi.string(data.Buf, data.BufTextLen)
		state.cursor = data.CursorPos
		state.selection_start = data.SelectionStart
		state.selection_end = data.SelectionEnd
		return 0
	end
	TextEditCallback = ffi.cast('int (*)(ImGuiInputTextCallbackData* data)', TextEditCallback)

end)

imgui.OnFrame(
    function() return MODULE.Initial.Window[0] end,
    function(player)
        imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
        imgui.Begin(fa.GEARS .. u8' Первичная настройка хелпера ' .. fa.GEARS, MODULE.Initial.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
        change_dpi()
		local previous_step = MODULE.Initial.step
		if MODULE.Initial.step == 0 then
			if _G.helper_logo == nil and doesFileExist(config_dir .. '/Resourse/logo.png') then
				_G.helper_logo = imgui.CreateTextureFromFile(config_dir .. '/Resourse/logo.png') or false
			end
			if _G.helper_logo then
				imgui.Image(_G.helper_logo, imgui.ImVec2(520 * settings.ui.dpi, 150 * settings.ui.dpi))
			else
			 	imgui.BeginChild('##init1_1', imgui.ImVec2(520 * settings.ui.dpi, 150 * settings.ui.dpi), true)
				imgui.Text("\n\n")
				imgui.CenterTextDisabled(u8('Не удалось загрузить доп. ресурсы хелпера (логотип и другие)!\n\n'))
				imgui.CenterTextDisabled(u8('Для автоматической загрузки временно включите VPN'))
				imgui.CenterTextDisabled(u8('Либо скачайте SmartVEH.json и папку Resourse вручную по ссылке ниже'))
				imgui.CenterUnderlineText("https://github.com/MTGMODS/arizona-helper")
				if imgui.IsItemClicked() then openLink('https://github.com/MTGMODS/arizona-helper') end
				imgui.EndChild()
			end
			imgui.CenterText(u8("Настроим хелпер для комфортной игры"))
			imgui.Separator()
			imgui.CenterText(u8("Выберите способ настройки:"))
			if imgui.CenterButton(fa.CIRCLE_ARROW_RIGHT .. u8(' Автоматически через /stats ') .. fa.CIRCLE_ARROW_LEFT) then
				check_stats = 'setup'
				sampSendChat('/stats')
				MODULE.Initial.Window[0] = false
			end
			if imgui.CenterButton(fa.CIRCLE_ARROW_RIGHT .. u8(' Настроить вручную ') .. fa.CIRCLE_ARROW_LEFT) then
				MODULE.Initial.fraction_type_selector = 0
				MODULE.Initial.step = 1
			end
			imgui.Separator()
			imgui.CenterText(u8("Продолжая использование хелпера, вы соглашаетесь с:"))
			imgui.CenterUnderlineText(u8("Пользовательское соглашение и политика конфиденциальности"))
			if imgui.IsItemHovered() then
				imgui.BeginTooltip()
				imgui.Text('https://mtgmods.com/terms')
				imgui.EndTooltip()
			end
			if imgui.IsItemClicked() then openLink('https://mtgmods.com/terms') end
		elseif MODULE.Initial.step == 1 then
			imgui.CenterText(u8('Выберите категорию вашей организации:'))

			local function render_org_block(org_num, icon, name, fractions, tags)
				if imgui.BeginChild('##init1_'..org_num, imgui.ImVec2(170 * settings.ui.dpi, 45 * settings.ui.dpi), (MODULE.Initial.fraction_type_selector == org_num)) then
					if not (MODULE.Initial.fraction_type_selector == org_num) then imgui.SetCursorPos(imgui.ImVec2(0, 5 * settings.ui.dpi)) end
					imgui.CenterText(icon .. u8(' '..name))
					imgui.CenterTextDisabled(u8(fractions))
				end
				imgui.EndChild()
				if imgui.IsItemClicked() then
					MODULE.Initial.fraction_type_selector = org_num
					MODULE.Initial.fraction_type_selector_text = name
					MODULE.Initial.fraction_type_icon = icon
				end
			end
			render_org_block(1, fa.BUILDING_SHIELD, 'Мин.Юстиции', 'ЛСПД/ЛВПД/СФПД/ФБР/РКШ')
			imgui.SameLine()
			render_org_block(2, fa.HOSPITAL, 'Мин.Здрав.', 'ЛСМЦ/ЛВМЦ/СФМЦ/ДМЦ')
			imgui.SameLine()
			render_org_block(3, fa.BUILDING_SHIELD, 'Мин.Обороны', 'ЛСа/СФА/ВС/ТСР/ФСИН')
			render_org_block(4, fa.BUILDING_NGO, 'Масс.Медиа', 'СМИ ЛС/ЛВ/СФ/ВС/АЗ')
			imgui.SameLine()
			render_org_block(5, fa.BUILDING_COLUMNS, 'Центральный аппарат', 'Право/ГЦЛ/СТК/МРЭО')
			imgui.SameLine()
			render_org_block(6, fa.HOTEL, 'Пожарная часть', 'ПД')
			render_org_block(7, fa.TORII_GATE, 'Мафия', 'YKZ/LCN/RM/WMC/TRB')
			imgui.SameLine()
			render_org_block(8, fa.BUILDING_WHEAT, 'Банда', 'Грув/Балас/Рифа/Вагос')
			imgui.SameLine()
			render_org_block(0, fa.BUILDING_CIRCLE_XMARK, 'Без организации', 'Биндер & Заметки')
			
			if imgui.Button(fa.CIRCLE_ARROW_LEFT .. u8(' Назад'), imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then MODULE.Initial.step = 0 end
			imgui.SameLine()
			if imgui.Button(u8('Подтвердить выбор ') .. fa.CIRCLE_ARROW_RIGHT, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
				MODULE.Initial.slider[0] = 1
				if MODULE.Initial.fraction_type_selector == 6 then
					MODULE.Initial.step2_result = 61
					MODULE.Initial.step = 3
				elseif MODULE.Initial.fraction_type_selector == 0 then
					MODULE.Initial.step2_result = 0
					modules.player.data.fraction_rank = 'Нету'
					modules.player.data.fraction_rank_number = 0
					MODULE.Initial.step = 4
				else
					MODULE.Initial.step = 2
				end
			end
		elseif MODULE.Initial.step == 2 then
    		imgui.CenterText(u8('Выберите организацию из категории "' .. MODULE.Initial.fraction_type_selector_text .. '":'))

			local function render_fraction_block(org_num, name, fraction_tag)
				if imgui.BeginChild('##init2_'..org_num, imgui.ImVec2(170 * settings.ui.dpi, 45 * settings.ui.dpi), (MODULE.Initial.fraction_selector == org_num)) then
					if not (MODULE.Initial.fraction_selector == org_num) then imgui.SetCursorPos(imgui.ImVec2(0, 5 * settings.ui.dpi)) end
					imgui.CenterText(u8(name))
					imgui.CenterTextDisabled(u8(fraction_tag))
				end
				imgui.EndChild()
				if imgui.IsItemClicked() then
					MODULE.Initial.fraction_selector = org_num
					MODULE.Initial.fraction_selector_text = name
					MODULE.Initial.step2_result = (MODULE.Initial.fraction_type_selector * 10) + org_num
				end
			end
			local orgs = {
				[1] = {
					{name = "Полиция Лос-Сантоса", 			tag = "ЛСПД"},
					{name = "Полиция Лас-Вентураса",		tag = "ЛВПД"},
					{name = "Полиция Сан-Фиерро", 			tag = "СФПД"},
					{name = "Областная полиция", 			tag = "РКШД"},
					{name = "S.W.A.T.", 					tag = "СВАТ"},
					{name = "Фед.Бюро Расследований", 		tag = "ФБР"},
					{name = "Городская полиция", 			tag = "ГУВД"},
					{name = "Полиция Южного", 				tag = "УВД"},
					{name = "Фед.Служба Безопасности", 		tag = "ФСБ"},
				},
				[2] = {
					{name = "Больница Лос-Сантоса",   		tag = "ЛСМЦ"},
					{name = "Больница Лас-Вентураса", 		tag = "ЛВМЦ"},
					{name = "Больница Сан-Фиерро", 			tag = "СФМЦ"},
					{name = "Больница Джефферсон", 			tag = "ДМЦ"},
					{name = "Больница Вайс-Сити", 			tag = "ВСМЦ"},
					{name = "Городская больница", 			tag = "СМП"},
					{name = "Больница Южного", 				tag = "МУСС"},
				},
				[3] = {
					{name = "Армия Лос-Сантоса", 			tag = "ЛСа"},
					{name = "Армия Сан-Фиерро", 			tag = "СФа"},
					{name = "Армия Арзамаса", 				tag = "ВС"},
					{name = "Тюрьма строгого режима LV", 		tag = "ТСР"},
					{name = "Фед. Служба Исп. Наказаний", 	tag = "ФСИН"},
				},
				[4] = {
					{name = "СМИ Лос-Сантоса", 				tag = "СМИ ЛС"},
					{name = "СМИ Лас-Вентураса", 			tag = "СМИ ЛВ"},
					{name = "СМИ Сан-Фиерро", 				tag = "СМИ СФ"},
					{name = "СМИ Вайс-Сити", 				tag = "СМИ ВС"},
					{name = "СМИ Арзамаса", 				tag = "НА"},
				},
				[5] = {
					{name = "Правительство", 				tag = "Право"},
					{name = "Центр лицензирования", 		tag = "ГЦЛ"},
					{name = "Страховая компания", 			tag = "СТК"},
					{name = "Судья", 						tag = "Судья"},
					{name = "МРЭО ГИБДД", 					tag = "МРЭО"},
				},
				[6] = {
					{name = "Пожарный департамент", 		tag = "ПД"},
				},
				[7] = {
					{name = "Yakuza", 						tag = "YKZ"},
					{name = "La Cosa Nostra", 				tag = "LCN"},
					{name = "Russian Mafia", 				tag = "RM"},
					{name = "Warlock MC", 					tag = "WMC"},
					{name = "Tierra Robada Bikers", 		tag = "TRB"},
					{name = "Столичная Мафия", 				tag = "СТМ"},
					{name = "Северная Мафия", 				tag = "СМ"},
					{name = "Южная Мафия", 					tag = "ЮМ"},
				},
				[8] = {
					{name = "Grove Street", 				tag = "Грув"},
					{name = "East Side Ballas", 			tag = "Балас"},
					{name = "Los Santos Vagos", 			tag = "Вагос"},
					{name = "The Rifa", 					tag = "Рифа"},
					{name = "Varrios Los Aztecas", 			tag = "Ацтек"},
					{name = "Night Wolves", 				tag = "Волки"},
				},
			}
			local org_list = orgs[MODULE.Initial.fraction_type_selector]
			for i, org in ipairs(org_list) do
				render_fraction_block(i, org.name, org.tag)
				if ((i % 3 ~= 0) and i ~= #org_list) then imgui.SameLine() end
			end

			if imgui.Button(fa.CIRCLE_ARROW_LEFT .. u8(' Назад'), imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then MODULE.Initial.step = 1 end
			imgui.SameLine()
			if imgui.Button(u8('Подтвердить выбор ') .. fa.CIRCLE_ARROW_RIGHT, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
				if MODULE.Initial.step2_result ~= 0 then MODULE.Initial.step = 3 end
			end
		elseif MODULE.Initial.step == 3 then
			imgui.CenterText(u8('Укажите вашу должность и номер ранга:'))
			imgui.PushItemWidth(520 * settings.ui.dpi)
			imgui.InputTextWithHint(u8'##input_fraction_rank', u8('Введите название вашей должности...'), MODULE.Initial.input, 256)
			imgui.PushItemWidth(520 * settings.ui.dpi)
			imgui.SliderInt('##fraction_rank_number', MODULE.Initial.slider, 1, 10)
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_ARROW_LEFT .. u8(' Назад'), imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
				if MODULE.Initial.fraction_type_selector == 6 then
					MODULE.Initial.step = 1 
				else
					imgui.StrCopy(MODULE.Initial.input, "")
					MODULE.Initial.step = 2
				end
			end
			imgui.SameLine()
			local rank_name = ffi.string(MODULE.Initial.input)
			if imgui.Button(u8('Продолжить ') .. fa.CIRCLE_ARROW_RIGHT, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) and rank_name ~= '' then
				modules.player.data.fraction_rank = u8:decode(rank_name)
				modules.player.data.fraction_rank_number = MODULE.Initial.slider[0]
				if modules.player.data.fraction_rank_number >= 9 then settings.general.auto_uninvite = true end
				MODULE.Initial.step = 4
			end
		elseif MODULE.Initial.step == 4 then
			imgui.CenterText(u8('Введите ваш полный игровой никнейм (на английском):'))
			imgui.PushItemWidth(520 * settings.ui.dpi)
			imgui.InputText(u8'##input_nick', MODULE.Initial.input, 256)
			local nick = u8:decode(ffi.string(MODULE.Initial.input))
			imgui.CenterTextDisabled(u8(translate(nick)))
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_ARROW_LEFT .. u8(' Назад'), imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
				imgui.StrCopy(MODULE.Initial.input, "")
				if MODULE.Initial.fraction_type_selector == 0 then MODULE.Initial.step = 1 else MODULE.Initial.step = 3 end
			end
			imgui.SameLine()
			if imgui.Button(u8('Завершить настройку ') .. fa.FLAG_CHECKERED, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) and nick ~= '' then
				modules.player.data.nick = nick
				modules.player.data.name_surname = translate(nick)
				MODULE.Initial.step = 5
			end
		elseif MODULE.Initial.step == 5 then
			local fraction_types = {
				{id = 0,  name = "Отсутствует",         	   mode = "none",       tag = "Нету"},
				{id = 11, name = "Полиция Лос-Сантоса",        mode = "police", 	tag = "ЛСПД"},
				{id = 12, name = "Полиция Лас-Вентураса",      mode = "police", 	tag = "ЛВПД"},
				{id = 13, name = "Полиция Сан-Фиерро",         mode = "police", 	tag = "СФПД"},
				{id = 14, name = "Областная полиция",          mode = "police", 	tag = "РКШД"},
				{id = 15, name = "S.W.A.T.",                   mode = "police", 	tag = "СВАТ"},
				{id = 16, name = "Фед.Бюро Расследований",    mode = "fbi",    	tag = "ФБР"},
				{id = 17, name = "Городская полиция",          mode = "police",	 	tag = "ГУВД"},
				{id = 18, name = "Полиция Южного",             mode = "police", 	tag = "УВД"},
				{id = 19, name = "Фед.Служба Безопасности",   mode = "fbi",    	tag = "ФСБ"},
				{id = 21, name = "Больница Лос-Сантоса",       mode = "hospital", 	tag = "ЛСМЦ"},
				{id = 22, name = "Больница Лас-Вентураса",     mode = "hospital", 	tag = "ЛВМЦ"},
				{id = 23, name = "Больница Сан-Фиерро",        mode = "hospital", 	tag = "СФМЦ"},
				{id = 24, name = "Больница Джефферсон",        mode = "hospital", 	tag = "ДМЦ"},
				{id = 25, name = "Больница Вайс-Сити",         mode = "hospital", 	tag = "ВСМЦ"},
				{id = 26, name = "Городская больница",         mode = "hospital", 	tag = "СМП"},
				{id = 27, name = "Больница Южного",            mode = "hospital", 	tag = "МУСС"},
				{id = 31, name = "Армия Лос-Сантоса",          mode = "army", 		tag = "ЛСа"},
				{id = 32, name = "Армия Сан-Фиерро",           mode = "army", 		tag = "СФа"},
				{id = 33, name = "Армия Арзамаса",             mode = "army", 		tag = "ВС"},
				{id = 34, name = "Тюрьма Строгого Режима LV",  mode = "prison", 	tag = "ТСР"},
				{id = 35, name = "Фед. Служба Исп. Наказаний", mode = "prison", 	tag = "ФСИН"},
				{id = 41, name = "СМИ Лос-Сантоса",            mode = "smi",	 	tag = "СМИ ЛС"},
				{id = 42, name = "СМИ Лас-Вентураса",          mode = "smi", 		tag = "СМИ ЛВ"},
				{id = 43, name = "СМИ Сан-Фиерро",             mode = "smi", 		tag = "СМИ СФ"},
				{id = 44, name = "СМИ Вайс-Сити",              mode = "smi", 		tag = "СМИ ВС"},
				{id = 45, name = "СМИ Арзамаса",               mode = "smi", 		tag = "НА"},
				{id = 51, name = "Правительство",              mode = "gov", 		tag = "Право"},
				{id = 52, name = "Центр лицензирования",       mode = "lc", 		tag = "ГЦЛ"},
				{id = 53, name = "Страховая компания",         mode = "ins", 		tag = "СТК"},
				{id = 54, name = "Судья",                      mode = "judge", 		tag = "Судья"},
				{id = 55, name = "МРЭО ГИБДД",                 mode = "lc", 		tag = "МРЭО"},
				{id = 61, name = "Пожарный департамент",       mode = "fd", 		tag = "ПД"},
				{id = 71, name = "Yakuza",                     mode = "mafia",		tag = "YKZ"},
				{id = 72, name = "La Cosa Nostra",             mode = "mafia", 		tag = "ЛКН"},
				{id = 73, name = "Russian Mafia",              mode = "mafia", 		tag = "RM"},
				{id = 74, name = "Warlock MC",                 mode = "mafia", 		tag = "WMC"},
				{id = 75, name = "Tierra Robada Bikers",       mode = "mafia", 		tag = "ТРБ"},
				{id = 76, name = "Столичная Мафия",            mode = "mafia", 		tag = 'СТМ'},
				{id = 77, name = "Северная Мафия",             mode = "mafia", 		tag = "СМ"},
				{id = 78, name = "Южная Мафия",                mode = "mafia", 		tag = "ЮМ"},
				{id = 81, name = "Grove Street",               mode = "ghetto", 	tag = "Грув"},
				{id = 82, name = "East Side Ballas",           mode = "ghetto", 	tag = "Балас"},
				{id = 83, name = "Los Santos Vagos",           mode = "ghetto", 	tag = "Вагос"},
				{id = 84, name = "The Rifa",                   mode = "ghetto", 	tag = "Рифа"},
				{id = 85, name = "Varrios Los Aztecas",        mode = "ghetto", 	tag = "Ацтек"},
				{id = 86, name = "Night Wolves",               mode = "ghetto", 	tag = "Волки"},
			}
			for index, value in ipairs(fraction_types) do
				if value.id == MODULE.Initial.step2_result then
					settings.general.fraction_type = value.mode
					modules.player.data.fraction = value.name
					modules.player.data.fraction_tag = value.tag
					break
				end
			end
			reset_fraction_commands()
			import_fraction_data(settings.general.fraction_type)
			import_server_weapons()
			save_settings()
			save_module('player')
			save_module('departament')
			reload_script = true
			thisScript():reload()
		end

		if previous_step ~= 4 and MODULE.Initial.step == 4 then
			local found, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
			local nick = found and type(id) == 'number' and id >= 0 and sampGetPlayerNickname(id)
			imgui.StrCopy(MODULE.Initial.input, type(nick) == 'string' and u8(nick) or '')
		end
        imgui.End()
    end
)
--------------------------------------------- MAIN GUI ---------------------------------------------
local red_button_colors = {
	normal = imgui.ImVec4(0.62, 0.17, 0.17, 1),
	hovered = imgui.ImVec4(0.78, 0.22, 0.22, 1),
	active = imgui.ImVec4(0.48, 0.12, 0.12, 1),
	text = imgui.ImVec4(1, 1, 1, 1),
}
local function draw_menu_button(draw, red, ...)
	if not red then return draw(...) end
	imgui.PushStyleColor(imgui.Col.Button, red_button_colors.normal)
	imgui.PushStyleColor(imgui.Col.ButtonHovered, red_button_colors.hovered)
	imgui.PushStyleColor(imgui.Col.ButtonActive, red_button_colors.active)
	imgui.PushStyleColor(imgui.Col.Text, red_button_colors.text)
	local clicked = draw(...)
	imgui.PopStyleColor(4)
	return clicked
end

imgui.OnFrame(
    function() return MODULE.Main.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
		imgui.SetNextWindowSize(imgui.ImVec2(600 * settings.ui.dpi, 430	* settings.ui.dpi), imgui.Cond.FirstUseEver)
		imgui.Begin(getHelperIcon() .. " Arizona Helper " .. getHelperIcon() .. "##main", MODULE.Main.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize)
		change_dpi()
		if imgui.BeginTabBar(u8'Привет!') then	
			if imgui.BeginTabItem(fa.HOUSE .. (IS_MOBILE and u8(' Главная') or u8(' Главное меню'))) then
				if _G.helper_logo == nil and doesFileExist(config_dir .. '/Resourse/logo.png') then
					_G.helper_logo = imgui.CreateTextureFromFile(config_dir .. '/Resourse/logo.png') or false
				end
				if _G.helper_logo then
					imgui.Image(_G.helper_logo, imgui.ImVec2(589 * settings.ui.dpi, 140 * settings.ui.dpi))
				else
					if imgui.BeginChild('##1main', imgui.ImVec2(589 * settings.ui.dpi, 140 * settings.ui.dpi), true) then
						imgui.Text("\n\n")
						imgui.CenterTextDisabled(u8('Не удалось загрузить доп. ресурсы хелпера (логотип и другие)!\n\n'))
						imgui.CenterTextDisabled(u8('Для автоматической загрузки используйте VPN, или скачайте вручную'))
						imgui.CenterUnderlineText("https://github.com/MTGMODS/arizona-helper")
						if imgui.IsItemClicked() then openLink('https://github.com/MTGMODS/arizona-helper') end
					end
					imgui.EndChild()
				end
				if imgui.BeginChild('##2main', imgui.ImVec2(589 * settings.ui.dpi, 120 * settings.ui.dpi), true) then
					imgui.CenterText(getUserIcon() .. u8' Информация о персонаже ' .. getUserIcon())
					imgui.Separator()
					imgui.Columns(3)
					imgui.CenterColumnText(u8"Имя и фамилия:")
					imgui.SetColumnWidth(-1, 230 * settings.ui.dpi)
					imgui.NextColumn()
					imgui.CenterColumnText(u8(modules.player.data.name_surname) .. (modules.player.data.sex == 'Мужчина' and u8' (М)' or u8' (Ж)'))
					imgui.SetColumnWidth(-1, 250 * settings.ui.dpi)
					imgui.NextColumn()
					if imgui.CenterColumnSmallButton(fa.USER .. '##name_surname') then
						imgui.StrCopy(MODULE.Main.input, u8(translate(sampGetPlayerNickname(select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))))))
						imgui.StrCopy(MODULE.Initial.input, u8(modules.player.data.nick))
						imgui.OpenPopup(getUserIcon() .. u8' Имя и фамилия ' .. getUserIcon() .. '##name_surname')
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8'Изменить свой ник') end
					imgui.SameLine()
					if imgui.SmallButton(fa.PEN_TO_SQUARE .. '##sex') then
						modules.player.data.sex = (modules.player.data.sex ~= 'Мужчина') and 'Мужчина' or 'Женщина'
						save_module('player')
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8'Изменить пол персонажа') end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(getUserIcon() .. u8' Имя и фамилия ' .. getUserIcon() .. '##name_surname', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.PushItemWidth(205 * settings.ui.dpi)
						imgui.InputTextWithHint(u8'##name_surname', u8('Введите имя и фамилию вашего персонажа...'), MODULE.Main.input, 256)
						imgui.PushItemWidth(205 * settings.ui.dpi)
						if imgui.InputTextWithHint(u8'##nickname', u8('Введите ваш игровой никнейм...'), MODULE.Initial.input, 256) then
							imgui.StrCopy(MODULE.Main.input, u8(translate(u8:decode(ffi.string(MODULE.Initial.input)))))
						end
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_name_surname', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##save_name_surname', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							modules.player.data.name_surname = u8:decode(ffi.string(MODULE.Main.input))
							modules.player.data.nick = u8:decode(ffi.string(MODULE.Initial.input))
							save_module('player')
							imgui.CloseCurrentPopup()
						end
						imgui.End()
					end
					imgui.SetColumnWidth(-1, 100 * settings.ui.dpi)
					imgui.Columns(1)
					imgui.Separator()
					imgui.Columns(3)
					imgui.CenterColumnText(u8"Акцент:")
					imgui.NextColumn()
					if settings.general.accent_enable then
						local accent_display = modules.player.data.accent:gsub('%[(.-) акцент%]?:?', '%1')
						imgui.CenterColumnText(u8(accent_display))
					else 
						imgui.CenterColumnText(u8'Отключено')
					end
					imgui.NextColumn()
					if imgui.CenterColumnSmallButton(settings.general.accent_enable and fa.TOGGLE_ON or fa.TOGGLE_OFF .. '##accent') then
						settings.general.accent_enable = not settings.general.accent_enable
						save_module('player')
					end
					imgui.SameLine()
					if imgui.SmallButton(fa.PEN_TO_SQUARE .. '##accent') then
						imgui.StrCopy(MODULE.Main.input, u8(modules.player.data.accent))
						imgui.OpenPopup(getUserIcon() .. u8' Акцент персонажа ' .. getUserIcon() .. '##accent')
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8'Настроить акцент') end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(getUserIcon() .. u8' Акцент персонажа ' .. getUserIcon() .. '##accent', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.PushItemWidth(205 * settings.ui.dpi)
						imgui.InputTextWithHint(u8'##accent_input', u8('Введите акцент вашего персонажа...'), MODULE.Main.input, 256) 
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_accent', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##save_accent', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then 
							modules.player.data.accent = u8:decode(ffi.string(MODULE.Main.input))
							save_module('player')
							imgui.CloseCurrentPopup()
						end
						imgui.End()
					end
					imgui.Columns(1)
					imgui.Separator()
					imgui.Columns(3)
					imgui.CenterColumnText(u8"Организация:")
					imgui.NextColumn()
					imgui.CenterColumnText(u8(modules.player.data.fraction) .. ' [' .. u8(modules.player.data.fraction_tag) .. ']')
					imgui.NextColumn()
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.CenterColumnSmallButton(fa.GEAR .. '##fraction') then
						imgui.OpenPopup(getHelperIcon() .. u8' Смена организации ' .. getHelperIcon() .. '##fraction')
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(getHelperIcon() .. u8' Смена организации ' .. getHelperIcon() .. '##fraction', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.CenterText(u8('Вы действительно хотите изменить организацию?'))
						imgui.CenterText(u8('Все стандартные фракционные RP-команды будут сброшены!'))
						imgui.CenterText(u8('Но ваши личные RP-команды, которые вы добавляли, сохранятся'))
						imgui.Separator()
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_new_fraction', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.GEARS .. u8' Сменить фракцию##reset_fraction', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							MODULE.Initial.Window[0] = true
							MODULE.Main.Window[0] = false
						end
						imgui.End()
					end
					imgui.SameLine()
					if imgui.SmallButton(fa.PEN_TO_SQUARE .. "##fraction") then
						imgui.StrCopy(MODULE.Main.input, u8(modules.player.data.fraction))
						imgui.StrCopy(MODULE.Initial.input, u8(modules.player.data.fraction_tag))
						imgui.OpenPopup(getHelperIcon() .. u8' Организация ' .. getHelperIcon() .. '##fraction')
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(getHelperIcon() .. u8' Организация ' .. getHelperIcon() .. '##fraction', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.PushItemWidth(205 * settings.ui.dpi)
						imgui.InputTextWithHint(u8'##input_fraction_name', u8('Введите название вашей организации...'), MODULE.Main.input, 256)
						imgui.InputTextWithHint(u8'##input_fraction_tag', u8('Введите тег вашей организации...'), MODULE.Initial.input, 256)
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_fraction_edit', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##save_fraction_edit', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							modules.player.data.fraction = u8:decode(ffi.string(MODULE.Main.input))
							modules.player.data.fraction_tag = u8:decode(ffi.string(MODULE.Initial.input))
							save_module('player')
							imgui.CloseCurrentPopup()
						end
						imgui.End()
					end
					imgui.Columns(1)
					imgui.Separator()
					imgui.Columns(3)
					imgui.CenterColumnText(u8"Должность:")
					imgui.NextColumn()
					imgui.CenterColumnText(u8(modules.player.data.fraction_rank) .. " (" .. modules.player.data.fraction_rank_number .. ")")
					imgui.NextColumn()
					if imgui.CenterColumnSmallButton(fa.PASSPORT .. '##stats') then
						check_stats = true
						sampSendChat('/stats')
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8'Получить данные из /stats') end
					imgui.SameLine()
					if imgui.SmallButton(fa.PEN_TO_SQUARE .. "##rank") then
						imgui.StrCopy(MODULE.Main.input, u8(modules.player.data.fraction_rank))
						MODULE.Main.slider.rank[0] = modules.player.data.fraction_rank_number
						imgui.OpenPopup(getHelperIcon() .. u8' Должность в организации ' .. getHelperIcon() .. '##fraction_rank')
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(getHelperIcon() .. u8' Должность в организации ' .. getHelperIcon() .. '##fraction_rank', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.PushItemWidth(205 * settings.ui.dpi)
						imgui.InputTextWithHint(u8'##input_fraction_rank', u8('Введите название вашей должности...'), MODULE.Main.input, 256)
						imgui.PushItemWidth(205 * settings.ui.dpi)
						imgui.SliderInt('##fraction_rank_number', MODULE.Main.slider.rank, 1, 10)
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_fraction_rank', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##save_fraction_rank', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							local old_rank_number = modules.player.data.fraction_rank_number
							modules.player.data.fraction_rank = u8:decode(ffi.string(MODULE.Main.input))
							modules.player.data.fraction_rank_number = MODULE.Main.slider.rank[0]
							save_module('player')
							if old_rank_number < 9 and modules.player.data.fraction_rank_number >= 9 then
								msg("Поскольку вы стали " .. (modules.player.data.fraction_rank_number == 10 and 'лидером' or 'заместителем') .. ", нужно перезагрузить хелпер для применения доп. функций. Перезагрузка...")
								reload_script = true
								thisScript():reload()
							elseif old_rank_number >= 9 and modules.player.data.fraction_rank_number < 9 then
								msg("Поскольку вы уже не " .. (old_rank_number == 10 and 'лидер' or 'заместитель') .. ", нужно перезагрузить хелпер для применения доп. функций. Перезагрузка...")
								reload_script = true
								thisScript():reload()
							end
							imgui.CloseCurrentPopup()
						end
						imgui.End()
					end
					imgui.Columns(1)
				end
				imgui.EndChild()
				if imgui.BeginChild('##3main', imgui.ImVec2(589 * settings.ui.dpi, 97 * settings.ui.dpi), true) then
					imgui.CenterText(fa.CIRCLE_INFO .. u8' Информация о хелпере ' .. fa.CIRCLE_INFO)
					imgui.Separator()
					local version = thisScript().version
					local is_vip = version:find('VIP', 1, true)
					local version_color = IS_LAUNCHER_EDITION and ASSAINT.colors.launcher_version
						or (is_vip and ASSAINT.colors.vip or ASSAINT.colors.free_version)
					imgui.Text(fa.CIRCLE_INFO .. u8' Установленная версия:')
					imgui.SameLine()
					imgui.TextColored(version_color, u8(version))
					imgui.Separator()
					if is_vip then
						imgui.TextColored(ASSAINT.colors.vip, fa.CROWN .. u8(" VIP пользователь " .. MODULE.Activate.user .. "[" .. MODULE.Activate.id .. "]. Вам доступны все функции хелпера!"))
					elseif IS_LAUNCHER_EDITION then
						imgui.Text(fa.HAND_HOLDING_DOLLAR .. u8" Вы можете финансово поддержать разработчика хелпера (MTG MODS) донатом:")
						imgui.SameLine()
						if imgui.SmallButton(u8'Поддержать') then openLink('https://mtgmods.com/vip') end
					else
						imgui.TextColored(ASSAINT.colors.vip, fa.CROWN .. u8" Вы можете поддержать MTG MODS, приобретя подписку и получить доп.функции:")
						imgui.SameLine()
						if imgui.SmallButton(u8'Подписка') then openLink('https://mtgmods.com/vip') end
					end
					imgui.Separator()
					imgui.Text(fa.GLOBE ..u8" Ресурсы хелпера:")
					imgui.SameLine()
					if imgui.SmallButton(u8'Официальный сайт') then openLink('https://mtgmods.com/helper') end
					imgui.SameLine()
					if imgui.SmallButton(u8'Telegram канал') then openLink('https://t.me/mtgmods') end
					imgui.SameLine()
					if imgui.SmallButton(u8'Discord сервер') then openLink('https://discord.gg/qBPEYjfNhv') end
					imgui.SameLine()
					if imgui.SmallButton(u8'YouTube канал') then openLink('https://www.youtube.com/@mtg_mods/videos') end
				end
				imgui.EndChild()
				imgui.EndTabItem()
			end
			if imgui.BeginTabItem(fa.RECTANGLE_LIST .. u8' Команды') then 
				if imgui.BeginTabBar('Список всех команд') then
					if imgui.BeginTabItem(fa.BARS .. u8' Стандартные') then
						if imgui.BeginChild('##standart_cmds', imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true) then
							imgui.Columns(2)
							imgui.CenterColumnText(u8"Команда")
							imgui.SetColumnWidth(-1, 220 * settings.ui.dpi)
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Описание")
							imgui.SetColumnWidth(-1, 400 * settings.ui.dpi)
							imgui.Columns(1)
							imgui.Separator()
							imgui.Columns(2)
							imgui.CenterColumnText(u8"/stop")
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Остановить отыгровку любой RP-команды")
							imgui.Columns(1)
							imgui.Separator()
							imgui.Columns(2)
							imgui.CenterColumnText(u8"/pnv")
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Очки ночного видения")
							imgui.Columns(1)
							imgui.Separator()
							imgui.Columns(2)
							imgui.CenterColumnText(u8"/irv")
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Инфракрасные очки")
							imgui.Columns(1)
							imgui.Separator()
							imgui.Columns(2)
							imgui.CenterColumnText(u8"/cruise")
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Адаптивный круиз-контроль")
							imgui.Columns(1)
							imgui.Separator()
							imgui.Columns(2)
							imgui.CenterColumnText(u8"/cam")
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Режим свободной камеры")
							imgui.Columns(1)
							imgui.Separator()
							imgui.Columns(2)
							imgui.CenterColumnText(u8"/fov [20-135]")
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Поле зрения камеры")
							imgui.Columns(1)
							imgui.Separator()
							if settings.general.time_weather then
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/st [0-23]")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Смена часа")
								imgui.Columns(1)
								imgui.Separator()
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/sw [0-45]")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Смена погоды (кроме 8 и 16)")
								imgui.Columns(1)
								imgui.Separator()
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/bt /bw")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Заблокировать смену времени/погоды")
								imgui.Columns(1)
								imgui.Separator()
							end
							if not isMode('none') then
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/mb")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Кастомный /members")
								imgui.Columns(1)
								imgui.Separator()
							end
							if isMode('mafia') and settings.mafia.finkovozka.enable then
								imgui.Columns(2)
								imgui.CenterColumnText('/finka')
								imgui.NextColumn()
								imgui.CenterColumnText(u8'Инкассация: бизнесы, доходы и грузовик')
								imgui.Columns(1)
								imgui.Separator()
							end
							if not IS_MOBILE and modules.player.data.fraction_rank_number >= 6 then
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/frp")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Выдать /fractionrp в радиусе 5 м")
								imgui.Columns(1)
								imgui.Separator()
							end
							if not isMode('none') and modules.player.data.fraction_rank_number >= 9 then
								imgui.Columns(2)
								imgui.CenterColumnText('/premium')
								imgui.NextColumn()
								imgui.CenterColumnText(u8'Выдача премий по рангам')
								imgui.Columns(1)
								imgui.Separator()
							end
							if not (isMode('ghetto') or isMode('mafia') or isMode('none')) then
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/dep")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Рация департамента")
								imgui.Columns(1)
								imgui.Separator()
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/sob")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Проведение собеседования")
								imgui.Columns(1)
								imgui.Separator()
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/post")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Меню системы постов")
								imgui.Columns(1)
								imgui.Separator()
							end
							if isMode('gov') and settings.gov.custom_zeks then
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/zeks")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Меню списка заключенных")
								imgui.Columns(1)
								imgui.Separator()
							end
							if isMode('prison') then
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/pum")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Меню умного повышения срока")
								imgui.Columns(1)
								imgui.Separator()
							elseif isMode('police') or isMode('fbi') then
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/wanteds")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Меню общего списка /wanted")
								imgui.Columns(1)
								imgui.Separator()
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/patrool")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Меню патрулирования")
								imgui.Columns(1)
								imgui.Separator()
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/sum")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Меню умной выдачи розыска")
								imgui.Columns(1)
								imgui.Separator()
								imgui.Columns(2)
								imgui.CenterColumnText(u8"/tsm")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Меню умной выдачи штрафов")
								imgui.Columns(1)
								if not IS_LAUNCHER_EDITION then
									imgui.Separator()
									imgui.Columns(2)
									imgui.CenterColumnText(u8"/afind")
									imgui.NextColumn()
									imgui.CenterColumnText(u8"Флудер /find для поиска игрока по ID")
									imgui.Columns(1)
								end
							end
						end
						imgui.EndChild()
						imgui.EndTabItem()
					end
					function render_cmds(list_type)
						local isPersonal = list_type == 'personal'
						local isManage = list_type == 'fraction_manage'
						local cmd_array = isPersonal and modules.commands.data.personal or modules.commands.data[list_type].my
						if imgui.BeginChild('##commands_' .. list_type, imgui.ImVec2(589 * settings.ui.dpi, (isPersonal and 308 or 338) * settings.ui.dpi), true) then
							imgui.Columns(3)
							imgui.CenterColumnText(u8"Команда")
							imgui.SetColumnWidth(-1, 170 * settings.ui.dpi)
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Описание")
							imgui.SetColumnWidth(-1, 300 * settings.ui.dpi)
							imgui.NextColumn()
							imgui.CenterColumnText(u8"Действие")
							imgui.SetColumnWidth(-1, 150 * settings.ui.dpi)
							imgui.Columns(1)
							imgui.Separator()
							if isManage then
								imgui.Columns(3)
								imgui.CenterColumnText(u8"/fcleaner [кол-во дней]")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Уволить неактивных членов организации")
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Недоступно")
								imgui.Columns(1)
								imgui.Separator()
							end
							for index, command in ipairs(cmd_array) do
								imgui.Columns(3)
								if command.enable then imgui.CenterColumnText('/' .. u8(command.cmd)) else imgui.CenterColumnTextDisabled('/' .. u8(command.cmd)) end
								imgui.NextColumn()
								if command.enable then imgui.CenterColumnText(u8(command.description)) else imgui.CenterColumnTextDisabled(u8(command.description)) end
								imgui.NextColumn()
								if isPersonal then
									imgui.Text('  ')
									imgui.SameLine()
								else
									local style = imgui.GetStyle()
									local buttons_width = imgui.CalcTextSize(command.enable and fa.TOGGLE_ON or fa.TOGGLE_OFF).x
										+ imgui.CalcTextSize(fa.PEN_TO_SQUARE).x + style.FramePadding.x * 4 + style.ItemSpacing.x
									imgui.SetCursorPosX(imgui.GetColumnOffset() + (imgui.GetColumnWidth() - buttons_width) / 2)
								end
								if draw_menu_button(imgui.SmallButton, not command.enable, (command.enable and fa.TOGGLE_ON or fa.TOGGLE_OFF) .. '##' .. index) then
									command.enable = not command.enable
									if command.enable then
										command.enable = register_command(command.cmd, command.arg, command.text, tonumber(command.waiting), command) and true or false
										if hotkey_ok and not IS_MOBILE then createHotkeyForCommand(command) end
									else
										unregister_command(command.cmd, command)
									end
									save_module('commands')
								end
								if imgui.IsItemHovered() then
									local tooltip = command.enable and "Отключение команды /" or "Включение команды /"
									imgui.SetTooltip(u8(tooltip .. command.cmd))
								end
								imgui.SameLine()
								if imgui.SmallButton(fa.PEN_TO_SQUARE .. '##' .. index) then
									if command.arg == '' then
										MODULE.Binder.ComboTags[0] = 0
									elseif command.arg == '{arg}' then	
										MODULE.Binder.ComboTags[0] = 1
									elseif command.arg == '{id}' then
										MODULE.Binder.ComboTags[0] = 2
									elseif command.arg == '{id} {arg}' then
										MODULE.Binder.ComboTags[0] = 3
									elseif command.arg == '{id} {number} {arg}' then
										MODULE.Binder.ComboTags[0] = 4
									end
									MODULE.Binder.data = {
										change_waiting = command.waiting,
										change_cmd = command.cmd,
										change_text = command.text:gsub('&', '\n'),
										change_arg = command.arg,
										change_bind = command.bind or '[]',
										command_ref = command,
										command_list = cmd_array
									}
									MODULE.Binder.input_description = imgui.new.char[256](u8(command.description))
									MODULE.Binder.input_cmd = imgui.new.char[256](u8(command.cmd))
									MODULE.Binder.input_text = imgui.new.char[8192](u8(MODULE.Binder.data.change_text))
									MODULE.Binder.waiting_slider = imgui.new.float(tonumber(command.waiting))	
									MODULE.Binder.Window[0] = true
								end
								if imgui.IsItemHovered() then imgui.SetTooltip(u8"Изменение команды /"..command.cmd) end
								if isPersonal then
									imgui.SameLine()
									if draw_menu_button(imgui.SmallButton, true, fa.TRASH_CAN .. '##' .. index) then
										imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION ..  '##' .. index)
									end
									if imgui.IsItemHovered() then imgui.SetTooltip(u8"Удаление команды /"..command.cmd) end
									imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
									if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION ..  '##'  .. index, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
										change_dpi()
										imgui.CenterText(u8'Вы действительно хотите удалить команду /' .. u8(command.cmd) .. '?')
										imgui.Separator()
										if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##delete_cmd' .. index, imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
											imgui.CloseCurrentPopup()
										end
										imgui.SameLine()
										if imgui.Button(fa.TRASH_CAN .. u8' Удалить##delete_cmd' .. index, imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
											unregister_command(command.cmd, command)
											table.remove(cmd_array, index)
											save_module('commands')
											imgui.CloseCurrentPopup()
										end
										imgui.End()
									end
								end
								imgui.Columns(1)
								imgui.Separator()
							end
						end
						imgui.EndChild()
						if isPersonal and imgui.Button(fa.CIRCLE_PLUS .. u8' Создать новую команду##new_cmd_' .. list_type, imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then
							if #cmd_array >= 5 then
								msg_five_limit()
								return
							end
							local new_cmd = {cmd = '', description = '', text = '', arg = '', enable = true, waiting = '2', bind = "{}" }
							MODULE.Binder.data = {
								change_waiting = new_cmd.waiting,
								change_cmd = new_cmd.cmd,
								change_text = new_cmd.text,
								change_arg = new_cmd.arg,
								change_bind = new_cmd.bind,
									command_ref = new_cmd,
									is_new_command = true,
								command_list = cmd_array
							}
							MODULE.Binder.ComboTags[0] = 0
							MODULE.Binder.input_description = imgui.new.char[256]("")
							MODULE.Binder.input_cmd = imgui.new.char[256]("")
							MODULE.Binder.input_text = imgui.new.char[8192]("")
							MODULE.Binder.waiting_slider = imgui.new.float(1.5)
							MODULE.Binder.Window[0] = true
						end
					end
					if imgui.BeginTabItem(fa.BARS .. u8' Личные (биндер)') then
						render_cmds('personal')
						imgui.EndTabItem()
					end
					if imgui.BeginTabItem(fa.BARS .. u8' Фракционные RP') then
						if not isMode('none') then
							render_cmds('fraction')
						else
							if imgui.BeginChild('##no_rank_access', imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true) then
								imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine()
								imgui.CenterText(u8"У вас нет доступа к данным командам")
								imgui.NewLine()
								imgui.CenterText(u8"Необходимо состоять в любой организации для использования её команд")
								imgui.EndChild()
							end
						end
						imgui.EndTabItem()
					end
					if imgui.BeginTabItem(fa.BARS .. u8' Фракционные RP для 9/10') then
						if modules.player.data.fraction_rank_number == 9 or modules.player.data.fraction_rank_number == 10 then
							render_cmds('fraction_manage')
						else
							if imgui.BeginChild('##no_rank_access_9-10', imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true) then
								imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine() imgui.NewLine()
								imgui.CenterText(u8"У вас нет доступа к данным командам")
								imgui.NewLine()
								imgui.CenterText(u8"Необходимо иметь 9 или 10 ранг для использования управляющих команд")
								imgui.EndChild()
							end
						end
						imgui.EndTabItem()
					end
					imgui.EndTabBar()
				end
				imgui.EndTabItem()
			end
			if imgui.BeginTabItem(fa.COMPASS .. (IS_MOBILE and u8(' Меню') or u8(' Меню действий'))) then
				function render_fastmenu(name, use, text, text2)
					local is_leader = name == 'Leader FastMenu'
					if imgui.BeginChild('##fastmenu'..name, imgui.ImVec2(193.3 * settings.ui.dpi, 366 * settings.ui.dpi), true) then
						imgui.CenterText(u8(name))
						imgui.Separator()
						imgui.CenterText(u8("Использование:"))
						if is_leader and modules.player.data.fraction_rank_number < 9 then
							imgui.CenterText(u8"Вам недоступно, вы не 9/10")
						else
							imgui.CenterText(use)
							if hotkey_ok then
								imgui.CenterTextDisabled(u8('или'))
								imgui.CenterText(fa.COMPUTER_MOUSE .. u8(' ПКМ +'))
								imgui.SameLine()
								imgui.SetCursorPosY(80 * settings.ui.dpi)
								if not is_leader then
									if FastMenuHotKey:ShowHotKey() then
										settings.binds.fastmenu = encodeJson(FastMenuHotKey:GetHotKey())
										save_settings()
									end
								else
									if LeaderFastMenuHotKey:ShowHotKey() then
										settings.binds.leader_fastmenu = encodeJson(LeaderFastMenuHotKey:GetHotKey())
										save_settings()
									end
								end
							end
						end
						imgui.SetCursorPosY(150 * settings.ui.dpi)
						imgui.CenterText(fa.CIRCLE_INFO .. u8(" Описание:"))
						imgui.CenterText(u8(text))
						imgui.SetCursorPosY(240 * settings.ui.dpi)
						imgui.CenterText(fa.TAG .. u8(" Требуется аргумент:"))
						imgui.CenterText(u8(text2))
						imgui.SetCursorPosY(336 * settings.ui.dpi)
						if imgui.Button(fa.GEAR .. u8(' Настроить команды меню ') .. "##" .. name) then
							if is_leader and modules.player.data.fraction_rank_number < 9 then
								msg('Данное лидерское фастменю доступно только для 9 или 10 ранга!')
							else
								imgui.OpenPopup(fa.COMPASS .. u8' Настройка команд в ' .. u8(name) .. ' ' .. fa.COMPASS .. "##" .. name)
							end
						end
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.COMPASS .. u8' Настройка команд в ' .. u8(name) .. ' ' .. fa.COMPASS .. "##" .. name, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
							change_dpi()
							if imgui.BeginChild('##fastmenu_configurige'..name, imgui.ImVec2(591 * settings.ui.dpi, 365 * settings.ui.dpi), true) then
								local arr = is_leader and modules.commands.data.fraction_manage.my or get_fastmenu_commands()
								imgui.Columns(4)
								imgui.CenterColumnText(u8"Нахождение в меню")
								imgui.SetColumnWidth(-1, 135 * settings.ui.dpi)
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Команда")
								imgui.SetColumnWidth(-1, 150 * settings.ui.dpi)
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Описание")
								imgui.SetColumnWidth(-1, 230 * settings.ui.dpi)
								imgui.NextColumn()
								imgui.CenterColumnText(u8"Порядок")
								imgui.SetColumnWidth(-1, 70 * settings.ui.dpi)
								imgui.Columns(1)
								local no_id_commands = true
								local moved_index, target_index
								for index, value in ipairs(arr) do
									if value.arg == "{id}" then
										no_id_commands = false
										imgui.Separator()
										imgui.Columns(4)
										local btn = (value.in_fastmenu) and (fa.SQUARE_CHECK .. u8'  (есть)') or (fa.SQUARE .. u8'  (нет)')
										if imgui.CenterColumnSmallButton(btn .. '##' .. index, imgui.ImVec2(imgui.GetMiddleButtonX(5), 0)) then
											value.in_fastmenu = not value.in_fastmenu
											save_module('commands')
										end
										imgui.NextColumn()
										imgui.CenterColumnText('/' .. value.cmd)
										imgui.NextColumn()
										imgui.CenterColumnText(u8(value.description))
										imgui.NextColumn()
										if imgui.SmallButton(fa.ANGLE_UP .. '##up' .. index) and index > 1 then
											moved_index, target_index = index, index - 1
										end
										imgui.SameLine()
										if imgui.SmallButton(fa.ANGLE_DOWN .. '##down' .. index) and index < #arr then
											moved_index, target_index = index, index + 1
										end
										imgui.Columns(1)
									end
								end
								if moved_index then
									arr[moved_index], arr[target_index] = arr[target_index], arr[moved_index]
									if not is_leader then
										for order, command in ipairs(arr) do command.fastmenu_order = order end
									end
									save_module('commands')
								end
								if no_id_commands then
									imgui.Separator()
									imgui.NewLine()
									imgui.NewLine()
									imgui.NewLine()
									imgui.NewLine()
									imgui.NewLine()
									imgui.NewLine()
									imgui.NewLine()
									imgui.Separator()
									imgui.CenterText(fa.CIRCLE_EXCLAMATION .. u8" Внимание " .. fa.CIRCLE_EXCLAMATION)
									imgui.CenterText(u8("У вас нет RP-команд, которые принимают и используют аргумент {id}"))
									local list_name = is_leader and 'Фракционные RP для 9/10' or 'Личные (биндер)'
									imgui.CenterText(u8('Настройте их во вкладке «Команды» - «' .. list_name .. '».'))
								end
								imgui.Separator()
							end
							imgui.EndChild()
							if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##close_fast', imgui.ImVec2(591 * settings.ui.dpi, 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.End()
						end
					end
					imgui.EndChild()
				end
				render_fastmenu('FastMenu', u8'/hm ID' .. (IS_MOBILE and u8' или ' .. fa.KEYBOARD .. u8' Кнопочки' or ''), 'Быстрые RP-команды', '{id}')
				imgui.SameLine()
				render_fastmenu('Leader FastMenu', u8'/lm ID', 'Быстрые RP-команды 9-10', '{id}')
				imgui.SameLine()
				if imgui.BeginChild('##piemenu_editor', imgui.ImVec2(193.3 * settings.ui.dpi, 366 * settings.ui.dpi), true) then
					imgui.CenterText(u8("PieMenu"))
					imgui.Separator()
					imgui.CenterText(u8("Использование:"))
					if IS_MOBILE then
						imgui.CenterText(fa.KEYBOARD .. u8' Кнопочки')
					else
						imgui.CenterText(fa.COMPUTER_MOUSE .. u8' СКМ (колёсико)')
						if imgui.CenterButton(settings.general.piemenu and fa.TOGGLE_ON .. u8(' Отключить') or fa.TOGGLE_OFF .. u8(' Включить')) then
							if pie_ok then
								settings.general.piemenu = not settings.general.piemenu
								MODULE.PieMenu.Window[0] = settings.general.piemenu
								save_settings()
							else
								msg('У вас отсутствует библиотека PieMenu, невозможно включить/настроить круговое меню!')
							end
						end
					end
					imgui.SetCursorPosY(150 * settings.ui.dpi)
					imgui.CenterText(fa.CIRCLE_INFO .. u8(" Описание:"))
					imgui.CenterText(u8('Быстрый вызов команд'))
					imgui.SetCursorPosY(240 * settings.ui.dpi)
					imgui.CenterText(fa.TAG .. u8(" Требуется аргумент:"))
					imgui.CenterText(u8('Без аргумента'))
					imgui.SetCursorPosY(336 * settings.ui.dpi)
					if imgui.Button(fa.GEAR .. u8(' Настроить круговое меню ')) then
						if pie_ok then
							MODULE.PieMenu.editor.current = modules.piemenu.data
							imgui.OpenPopup(fa.COMPASS .. u8' Настройка PieMenu ' .. fa.COMPASS)
						else
							msg('У вас отсутствует библиотека PieMenu, невозможно включить/настроить круговое меню!')
						end
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(fa.COMPASS .. u8' Настройка PieMenu ' .. fa.COMPASS, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						if imgui.BeginChild('##piemenu_configurige', imgui.ImVec2(591 * settings.ui.dpi, 365 * settings.ui.dpi), true) then
							if MODULE.PieMenu.editor.title ~= '' then
								imgui.CenterText(u8('Редактирование подменю ') ..iconTextFormat(MODULE.PieMenu.editor.title))
								imgui.Separator()
							end
							for i, item in ipairs(MODULE.PieMenu.editor.current) do
								imgui.Columns(2)
								imgui.BulletText(iconTextFormat(item))
								imgui.NextColumn()
								if imgui.Button(fa.PEN_TO_SQUARE .. '##edit_' .. i) then
									MODULE.PieMenu.editor.item   = item
									MODULE.PieMenu.editor.name   = imgui.new.char[64](u8(item.name))
									MODULE.PieMenu.editor.action = imgui.new.char[256](u8(item.action or ''))
									MODULE.PieMenu.editor.icon   = item.icon or ''
									imgui.OpenPopup(fa.PEN_TO_SQUARE .. u8' Редактирование элемента ' .. fa.PEN_TO_SQUARE)
								end
								imgui.SameLine()
								if item.next then
									if imgui.Button(fa.GEAR .. '##open_' .. i) then
										table.insert(MODULE.PieMenu.editor.history, {title = MODULE.PieMenu.editor.title, items = MODULE.PieMenu.editor.current})
										MODULE.PieMenu.editor.current = item.next
										MODULE.PieMenu.editor.title = item
									end
									imgui.SameLine()
								end
								imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
								if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION ..  '##' .. item.name .. i, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
									change_dpi()
									imgui.CenterText(u8'Вы действительно хотите удалить ' .. u8(item.next and 'подменю ' or 'пункт ') .. iconTextFormat(item) .. '?')
									imgui.Separator()
									if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##delete' .. i, imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
										imgui.CloseCurrentPopup()
									end
									imgui.SameLine()
									if imgui.Button(fa.TRASH_CAN .. u8' Удалить##delete' .. i, imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
										table.remove(MODULE.PieMenu.editor.current, i)
										save_module('piemenu')
										imgui.CloseCurrentPopup()
									end
									imgui.End()
								end
								if imgui.Button(fa.TRASH_CAN .. '##del' .. i) then
									imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION ..  '##' .. item.name .. i)
								end
								imgui.Columns(1)
								imgui.Separator()
							end
							imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
							if imgui.BeginPopupModal(fa.PEN_TO_SQUARE .. u8' Редактирование элемента ' .. fa.PEN_TO_SQUARE, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
								change_dpi()
								imgui.CenterText(fa.SIGNATURE .. u8' Название:')
								imgui.PushItemWidth(205 * settings.ui.dpi)
								imgui.InputTextWithHint(u8'##name', u8'Лучше EN для меньшего размера', MODULE.PieMenu.editor.name, 64)
								imgui.Separator()
								
								---@diagnostic disable-next-line: inject-field, undefined-field
								if not MODULE.PieMenu.editor.item.next then
									imgui.CenterText(fa.CIRCLE_PLAY ..  u8' Действие (в чат):')
									imgui.PushItemWidth(205 * settings.ui.dpi)
									imgui.InputTextWithHint(u8'##action', u8'Любой текст/команда для чата', MODULE.PieMenu.editor.action, 256)
								else
									imgui.CenterText(fa.CIRCLE_PLAY ..  u8' Действие:')
									imgui.CenterText(u8'Открывает пункты внутри себя')
								end
								imgui.Separator()
								imgui.CenterText(fa.IMAGE .. u8' Иконка в интерфейсе:')
								if MODULE.PieMenu.editor.icon ~= '' then
									imgui.SameLine()
									imgui.Text(fa[MODULE.PieMenu.editor.icon])
								end
								imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
								imgui.SetNextWindowSize(imgui.ImVec2(250 * settings.ui.dpi, 295 * settings.ui.dpi), imgui.Cond.FirstUseEver)
								if imgui.BeginPopupModal(fa.IMAGE .. u8' Выбор иконки элемента PieMenu ' .. fa.IMAGE, nil, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
									imgui.PushItemWidth(240 * settings.ui.dpi)
									imgui.InputTextWithHint('##icon_filter', u8'Ищите иконки по названию на англ...', MODULE.Icons.input, 32)
									local filter = ffi.string(MODULE.Icons.input):upper()
									imgui.GetStyle().ScrollbarSize = 17 * settings.ui.dpi
									if imgui.BeginChild('##icons', imgui.ImVec2(240 * settings.ui.dpi, 200 * settings.ui.dpi), true) then
										imgui.ClippedList(getIconGuiRows(filter), function(key)
											if imgui.Selectable(fa[key] .. ' ' .. key) then
												MODULE.PieMenu.editor.icon = key
												imgui.CloseCurrentPopup()
											end
										end)
									end
									imgui.EndChild()
									imgui.GetStyle().ScrollbarSize = (IS_MOBILE and 15 or 10) * settings.ui.dpi
									if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
										imgui.CloseCurrentPopup()
									end
									imgui.EndPopup()
								end
								if imgui.Button(fa.HAND_POINT_RIGHT .. u8' Выбрать иконку из списка ' .. fa.HAND_POINT_LEFT) then
									imgui.OpenPopup(fa.IMAGE .. u8' Выбор иконки элемента PieMenu ' .. fa.IMAGE)
								end
								imgui.Separator()
								if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##pie_editor', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
									imgui.CloseCurrentPopup()
								end
								imgui.SameLine()
								if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##pie_editor', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
									---@diagnostic disable: inject-field, undefined-field
									MODULE.PieMenu.editor.item.name = u8:decode(ffi.string(MODULE.PieMenu.editor.name))
									MODULE.PieMenu.editor.item.icon = MODULE.PieMenu.editor.icon
									if not MODULE.PieMenu.editor.item.next then
										MODULE.PieMenu.editor.item.action = u8:decode(ffi.string(MODULE.PieMenu.editor.action))
									end
									---@diagnostic enable: inject-field, undefined-field
									save_module('piemenu')
									imgui.CloseCurrentPopup()
								end
								imgui.EndPopup()
							end
						end
						imgui.EndChild()
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.CIRCLE_PLUS .. u8' Выберите что именно нужно добавить ' .. fa.CIRCLE_PLUS, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
							change_dpi()
							if imgui.ItemSelector(u8'', { u8'Один пункт', u8'Подменю для пунктов' }, MODULE.PieMenu.editor.selector, 200 * settings.ui.dpi) then
								local bool = (MODULE.PieMenu.editor.selector[0] ~= 2)
								local number = #MODULE.PieMenu.editor.current
								if number >= 5 then
									msg_five_limit()
								else
								number = number + 1
								if bool then
									table.insert(MODULE.PieMenu.editor.current, {name = 'Item ' .. number, icon = '', action = 'Item ' .. number})
								else
									table.insert(MODULE.PieMenu.editor.current, {name = 'SubMenu ' .. number, icon = '', next = {}})
								end
								save_module('piemenu')
								end
								imgui.CloseCurrentPopup()
							end
							imgui.End()
						end
						if MODULE.PieMenu.editor.current == modules.piemenu.data then
							if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить пункт/подменю##add_pie_item', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
								imgui.OpenPopup(fa.CIRCLE_PLUS .. u8' Выберите что именно нужно добавить ' .. fa.CIRCLE_PLUS)
							end
							imgui.SameLine()
							if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##close_pie_editor', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
						else
							if imgui.Button(fa.ARROW_LEFT .. u8' Назад##pie_editor_menu', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
								local prev = table.remove(MODULE.PieMenu.editor.history)
								MODULE.PieMenu.editor.current = prev.items
								MODULE.PieMenu.editor.title = prev.title
							end
							imgui.SameLine()
							if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить пункт/подменю##add_pie_item', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
								imgui.OpenPopup(fa.CIRCLE_PLUS .. u8' Выберите что именно нужно добавить ' .. fa.CIRCLE_PLUS)
							end
							imgui.SameLine()
							if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##close_pie_editor', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
						end
						imgui.End()
					end
				end
				imgui.EndChild()
				imgui.EndTabItem() 
			end
			if imgui.BeginTabItem(fa.ROBOT .. u8' Ассистент') then
				ASSAINT.render()
				imgui.EndTabItem()
			end
			if IS_MOBILE and imgui.BeginTabItem(fa.KEYBOARD .. u8' Кнопочки') then
				if imgui.BeginChild('##mobile_buttons', imgui.ImVec2(589 * settings.ui.dpi, 337 * settings.ui.dpi), true) then
					imgui.Columns(3)
					imgui.CenterColumnText(u8'Кнопка')
					imgui.SetColumnWidth(-1, 200 * settings.ui.dpi)
					imgui.NextColumn()
					imgui.CenterColumnText(u8'Действие кнопки')
					imgui.SetColumnWidth(-1, 250 * settings.ui.dpi)
					imgui.NextColumn()
					imgui.CenterColumnText(u8'Управление')
					imgui.SetColumnWidth(-1, 120 * settings.ui.dpi)
					imgui.Columns(1)
					imgui.Separator()
					imgui.Columns(3)
					if settings.general.mobile_fastmenu_button then
						imgui.CenterColumnText(fa.IMAGE_PORTRAIT .. u8(' Взаимодействие'))
					else
						imgui.CenterColumnTextDisabled(fa.IMAGE_PORTRAIT .. u8(' Взаимодействие'))
					end
					imgui.NextColumn()
					if settings.general.mobile_fastmenu_button then
						imgui.CenterColumnText(u8('Быстрый аналог /hm ID'))
					else
						imgui.CenterColumnTextDisabled(u8('Быстрый аналог /hm ID'))
					end
					imgui.NextColumn()
					if imgui.CenterColumnSmallButton((settings.general.mobile_fastmenu_button and fa.TOGGLE_ON or fa.TOGGLE_OFF) .. '##mobile_fastmenu_button') then
						settings.general.mobile_fastmenu_button = not settings.general.mobile_fastmenu_button
						MODULE.FastMenuButton.Window[0] = settings.general.mobile_fastmenu_button
						save_settings()
					end
					if imgui.IsItemHovered() then
						imgui.SetTooltip(u8(settings.general.mobile_fastmenu_button and "Отключить кнопку" or "Включить кнопку"))
					end
					imgui.Columns(1)
					imgui.Separator()
					imgui.Columns(3)
					if settings.general.mobile_stop_button then
						imgui.CenterColumnText(fa.CIRCLE_STOP..u8' Остановить отыгровку')
					else
						imgui.CenterColumnTextDisabled(fa.CIRCLE_STOP..u8' Остановить отыгровку')
					end
					imgui.NextColumn()
					if settings.general.mobile_stop_button then
						imgui.CenterColumnText(u8('Быстрый аналог /stop'))
					else
						imgui.CenterColumnTextDisabled(u8('Быстрый аналог /stop'))
					end
					imgui.NextColumn()
					if imgui.CenterColumnSmallButton((settings.general.mobile_stop_button and fa.TOGGLE_ON or fa.TOGGLE_OFF) .. '##mobile_stop_button') then
						settings.general.mobile_stop_button = not settings.general.mobile_stop_button
						save_settings()
					end
					if imgui.IsItemHovered() then
						imgui.SetTooltip(u8(settings.general.mobile_stop_button and "Отключить кнопку" or "Включить кнопку"))
					end
					imgui.Columns(1)
					imgui.Separator()

					imgui.Columns(3)
					if settings.general.piemenu then
						imgui.CenterColumnText(fa.GEAR .. u8(' PieMenu'))
					else
						imgui.CenterColumnTextDisabled(fa.GEAR .. u8(' PieMenu'))
					end
					imgui.NextColumn()
					if settings.general.piemenu then
						imgui.CenterColumnText(u8('Открыть круговое меню'))
					else
						imgui.CenterColumnTextDisabled(u8('Открыть круговое меню'))
					end
					imgui.NextColumn()
					if imgui.CenterColumnSmallButton((settings.general.piemenu and fa.TOGGLE_ON or fa.TOGGLE_OFF) .. '##mobile_piemenu_button') then
						if pie_ok then
							settings.general.piemenu = not settings.general.piemenu
							MODULE.PieMenu.Window[0] = settings.general.piemenu
							save_settings()
						else
							msg('У вас отсутствует библиотека PieMenu, невозможно включить/настроить круговое меню!')
						end
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8(settings.general.piemenu and "Отключить кнопку" or "Включить кнопку")) end
					imgui.Columns(1)
					imgui.Separator()
					for index, button in ipairs(modules.buttons.data) do
						imgui.Columns(3)
						if button.enable then
							imgui.CenterColumnText(iconTextFormat(button))
						else
							imgui.CenterColumnTextDisabled(iconTextFormat(button))
						end
						imgui.NextColumn()
						if button.enable then imgui.CenterColumnText(u8(button.action)) else imgui.CenterColumnTextDisabled(u8(button.action)) end
						imgui.NextColumn()
						imgui.SetCursorPosX(imgui.GetCursorPos().x + 17 * settings.ui.dpi)
						if imgui.SmallButton((button.enable and fa.TOGGLE_ON or fa.TOGGLE_OFF) .. '##mb_toggle' .. index) then
							button.enable = not button.enable
							local button_window = MODULE.Buttons.Windows[button]
							if button_window then
								button_window[0] = button.enable
							else
								msg('Кнопка заработает только после перезагрузки хелпера или перезахода в игру!')
								play_sound()
							end
							save_module('buttons')
						end
						if imgui.IsItemHovered() then imgui.SetTooltip(u8(button.enable and "Отключить кнопку" or "Включить кнопку")) end
						imgui.SameLine()
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.PEN_TO_SQUARE .. u8' Редактирование кнопки ' .. fa.PEN_TO_SQUARE .. '##' .. index, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
							change_dpi()
							imgui.CenterText(fa.SIGNATURE .. u8' Название:')
							imgui.PushItemWidth(205 * settings.ui.dpi)
							imgui.InputTextWithHint(u8'##name', u8'Текст, который будет на кнопке', MODULE.Buttons.Editor.name, 64)
							imgui.Separator()
							imgui.CenterText(fa.CIRCLE_PLAY ..  u8' Действие (в чат):')
							imgui.PushItemWidth(205 * settings.ui.dpi)
							imgui.InputTextWithHint(u8'##action', u8'Любой текст/команда для чата', MODULE.Buttons.Editor.action, 256)
							imgui.Separator()
							imgui.CenterText(fa.IMAGE .. u8' Иконка:')
							if button.icon ~= '' then
								imgui.SameLine()
								imgui.Text(fa[button.icon])
							end
							imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
							imgui.SetNextWindowSize(imgui.ImVec2(250 * settings.ui.dpi, 295 * settings.ui.dpi), imgui.Cond.FirstUseEver)
							if imgui.BeginPopupModal(fa.IMAGE .. u8' Выбор иконки для кнопки ' .. fa.IMAGE, nil, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
								imgui.PushItemWidth(240 * settings.ui.dpi)
								imgui.InputTextWithHint('##icon_filter', u8'Ищите иконки по названию на англ...', MODULE.Icons.input, 32)
								local filter = ffi.string(MODULE.Icons.input):upper()
								imgui.GetStyle().ScrollbarSize = 17 * settings.ui.dpi
								if imgui.BeginChild('##icons', imgui.ImVec2(240 * settings.ui.dpi, 200 * settings.ui.dpi), true) then
									imgui.ClippedList(getIconGuiRows(filter), function(key)
										if imgui.Selectable(fa[key] .. ' ' .. key) then
											button.icon = key
											imgui.CloseCurrentPopup()
										end
									end)
								end
								imgui.EndChild()
								imgui.GetStyle().ScrollbarSize = (IS_MOBILE and 15 or 10) * settings.ui.dpi
								if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
									imgui.CloseCurrentPopup()
								end
								imgui.EndPopup()
							end
							if imgui.Button(fa.HAND_POINT_RIGHT .. u8' Выбрать иконку из списка ' .. fa.HAND_POINT_LEFT) then
								imgui.OpenPopup(fa.IMAGE .. u8' Выбор иконки для кнопки ' .. fa.IMAGE)
							end
							imgui.Separator()
							imgui.CenterText(fa.MAXIMIZE .. u8(" Размер (X, Y):"))
							imgui.PushItemWidth(100 * settings.ui.dpi)
							imgui.SliderInt(u8"##sizex", MODULE.Buttons.Editor.size.x, 1, 500)
							imgui.SameLine()
							imgui.PushItemWidth(100 * settings.ui.dpi)
							imgui.SliderInt(u8"##sizey", MODULE.Buttons.Editor.size.y, 1, 500)
							imgui.Separator()
							imgui.CenterText(fa.DRAW_POLYGON .. u8(" Позиция на экране:"))
							imgui.CenterText(u8('Зажмите кнопку в углу и двигайте'))
							imgui.Separator()
							if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.SameLine()
							if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить', imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
								button.name = u8:decode(ffi.string(MODULE.Buttons.Editor.name))
								button.action = u8:decode(ffi.string(MODULE.Buttons.Editor.action))
								button.size.x = MODULE.Buttons.Editor.size.x[0]
								button.size.y = MODULE.Buttons.Editor.size.y[0]
								save_module('buttons')
								msg('Размер изменится только после перезагрузки хелпера или перезахода в игру!')
								play_sound()
								imgui.CloseCurrentPopup()
							end
							imgui.EndPopup()
						end

						if imgui.CenterColumnSmallButton(fa.PEN_TO_SQUARE .. '##mb_edit' .. index) then
							imgui.StrCopy(MODULE.Buttons.Editor.name, u8(button.name))
							imgui.StrCopy(MODULE.Buttons.Editor.action, u8(button.action))
							MODULE.Buttons.Editor.size.x  = imgui.new.int(button.size.x)
							MODULE.Buttons.Editor.size.y  = imgui.new.int(button.size.y)
							imgui.OpenPopup(fa.PEN_TO_SQUARE .. u8' Редактирование кнопки ' .. fa.PEN_TO_SQUARE .. '##' .. index)
						end
						if imgui.IsItemHovered() then imgui.SetTooltip(u8("Редактировать кнопку")) end
						imgui.SameLine()
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION ..  '##' .. index, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
							change_dpi()
							imgui.CenterText(u8("Вы действительно хотите удалить \"" .. button.name .. "\"?"))
							imgui.Separator()
							if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.SameLine()
							if imgui.Button(fa.TRASH_CAN .. u8' Удалить', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
								table.remove(modules.buttons.data, index)
								save_module('buttons')
								local button_window = MODULE.Buttons.Windows[button]
								if button_window then
									button_window[0] = false
									MODULE.Buttons.Windows[button] = nil
								end
								imgui.CloseCurrentPopup()
							end
							imgui.EndPopup()
						end
						if imgui.SmallButton(fa.TRASH_CAN .. '##mb_delete' .. index) then
							imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION ..  '##' .. index)
						end
						if imgui.IsItemHovered() then imgui.SetTooltip(u8("Удалить кнопку")) end
						imgui.Columns(1)
						imgui.Separator()
					end
					imgui.EndChild()
				end
				if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить кнопку##add_mobile_button', imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then
								if #modules.buttons.data >= 5 then
									msg_five_limit()
								else
									local new_button = {icon = '', name = 'Button ' .. (#modules.buttons.data + 1), action = '', enable = false,  size = {x = 100, y = 25}, pos = {x = sizeX / 2, y = sizeY / 2}}
									table.insert(modules.buttons.data, new_button)
									save_module('buttons')
								end
				end
				imgui.EndTabItem()
			end
			if imgui.BeginTabItem(fa.FILE_PEN..u8' Заметки') then 
			 	imgui.BeginChild('##notes1', imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true)
				imgui.Columns(2)
				imgui.CenterColumnText(u8"Список ваших заметок и шпаргалок:")
				imgui.SetColumnWidth(-1, 495 * settings.ui.dpi)
				imgui.NextColumn()
				imgui.CenterColumnText(u8"Действия")
				imgui.SetColumnWidth(-1, 150 * settings.ui.dpi)
				imgui.Columns(1)
				imgui.Separator()
				for i, note in ipairs(modules.notes.data) do
					imgui.Columns(2)
					imgui.CenterColumnText(u8(note.note_name))
					imgui.NextColumn()
					if imgui.SmallButton(fa.UP_RIGHT_FROM_SQUARE .. '##' .. i) then
						MODULE.Note.show_note_name = u8(note.note_name)
						MODULE.Note.show_note_text = u8(note.note_text)
						MODULE.Note.Window[0] = true
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8'Открыть заметку "' .. u8(note.note_name) .. '"') end
					imgui.SameLine()
					if imgui.SmallButton(fa.PEN_TO_SQUARE .. '##' .. i) then
						local note_text = note.note_text:gsub('&','\n')
						MODULE.Note.input_text = imgui.new.char[1048576](u8(note_text))
						MODULE.Note.input_name = imgui.new.char[256](u8(note.note_name))
						imgui.OpenPopup(fa.PEN_TO_SQUARE .. u8' Редактирование заметки ' .. fa.PEN_TO_SQUARE .. '##' .. i)	
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8'Редактирование заметки "' .. u8(note.note_name) .. '"') end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(fa.PEN_TO_SQUARE .. u8' Редактирование заметки ' .. fa.PEN_TO_SQUARE .. '##' .. i, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						if imgui.BeginChild('##node_edit_window', imgui.ImVec2(589 * settings.ui.dpi, 369 * settings.ui.dpi), true) then	
							imgui.PushItemWidth(578 * settings.ui.dpi)
							imgui.InputText(u8'##note_name', MODULE.Note.input_name, 256)
							imgui.InputTextMultiline("##note_text", MODULE.Note.input_text, 1048576, imgui.ImVec2(578 * settings.ui.dpi, 329 * settings.ui.dpi))
						end
						imgui.EndChild()
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена', imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then imgui.CloseCurrentPopup() end
						imgui.SameLine()
						if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить', imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
							note.note_name = u8:decode(ffi.string(MODULE.Note.input_name))
							local temp = u8:decode(ffi.string(MODULE.Note.input_text))
							note.note_text = temp:gsub('\n', '&')
							save_module('notes')
							imgui.CloseCurrentPopup()
						end
						imgui.End()
					end
					imgui.SameLine()
					if imgui.SmallButton(fa.TRASH_CAN .. '##' .. i) then
						imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##' .. i .. note.note_name)
					end
					if imgui.IsItemHovered() then imgui.SetTooltip(u8'Удаление заметки "' .. u8(note.note_name) .. '"') end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##' .. i .. note.note_name, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.CenterText(u8'Вы действительно хотите удалить заметку "' .. u8(note.note_name) .. '" ?')
						imgui.Separator()
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отменить', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.TRASH_CAN .. u8' Удалить', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							table.remove(modules.notes.data, i)
							save_module('notes')
							imgui.CloseCurrentPopup()
						end
						imgui.End()
					end
					imgui.Columns(1)
					imgui.Separator()
				end
				imgui.EndChild()
				if imgui.Button(fa.CIRCLE_PLUS .. u8' Создать заметку', imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then
					if #modules.notes.data >= 5 then
						msg_five_limit()
					else
						table.insert(modules.notes.data, {note_name = "Новая заметка " .. #modules.notes.data + 1, note_text = "Текст вашей новой заметки"})
						save_module('notes')
					end
				end
				imgui.EndTabItem()
			end
			if imgui.BeginTabItem(fa.GEAR..u8' Настройки') then
				if imgui.BeginChild('##analytics_settings', imgui.ImVec2(589 * settings.ui.dpi, 105 * settings.ui.dpi), true) then
					imgui.CenterText(fa.CIRCLE_INFO .. u8' Аналитика использования хелпера ' .. fa.CIRCLE_INFO)
					imgui.Separator()
					if imgui.Checkbox(u8' Отправлять данные об использовании хелпера', MODULE.Main.checkbox.analytics) then
						local previous = settings.general.analytics
						settings.general.analytics = MODULE.Main.checkbox.analytics[0]
						if not save_settings() then
							settings.general.analytics = previous
							MODULE.Main.checkbox.analytics[0] = previous
							msg('Не удалось сохранить настройку аналитики.')
						end
					end
					imgui.TextWrapped(u8'При запуске будет отправляться: номер сервера, тип фракции, тип устройства, HWID.\nНа сайте хелпера (https://mtgmods.com/helper) доступна полностью открытая статистика использования хелпера всеми пользователи со всех серверов.')
					imgui.EndChild()
				end
				if imgui.BeginChild('##1settings', imgui.ImVec2(589 * settings.ui.dpi, 78 * settings.ui.dpi), true) then
					imgui.CenterText(fa.KEYBOARD .. u8' Управление хелпером ' .. fa.KEYBOARD)
					imgui.Separator()
					imgui.Columns(3, '##helper_controls', false)
					if hotkey_ok and MainMenuHotKey and CommandStopHotKey and ActionHotKey then
						for _, shortcut in ipairs({
							{u8'Открыть хелпер', MainMenuHotKey, 'mainmenu'},
							{u8'Остановить отыгровку', CommandStopHotKey, 'command_stop'},
							{u8'Подтвердить действие', ActionHotKey, 'action'},
						}) do
							imgui.CenterColumnText(shortcut[1])
							if shortcut[2]:ShowHotKey(imgui.ImVec2(-1, 0)) then
								settings.binds[shortcut[3]] = encodeJson(shortcut[2]:GetHotKey())
								save_settings()
							end
							imgui.NextColumn()
						end
					else
						imgui.CenterColumnText(u8'Открыть хелпер')
						imgui.CenterColumnText('/helper')
						imgui.NextColumn()
						imgui.CenterColumnText(u8'Открыть биндер')
						imgui.CenterColumnText('/binder')
						imgui.NextColumn()
						imgui.CenterColumnText(u8'Остановить отыгровку')
						imgui.CenterColumnText('/stop')
					end
					imgui.Columns(1)
					imgui.EndChild()
				end
				if imgui.BeginChild('##2settings', imgui.ImVec2(589 * settings.ui.dpi, 135 * settings.ui.dpi), true) then
					imgui.CenterText(fa.PALETTE .. u8(' Настройки интерфейса ') .. fa.PALETTE)
					imgui.Separator()
					imgui.Columns(4)
					imgui.CenterColumnText(fa.BRUSH .. u8(' Цвет'))
					if monet_ok then
						function moon_monet_edit()
							local r,g,b = MODULE.Main.mmcolor[0] * 255, MODULE.Main.mmcolor[1] * 255, MODULE.Main.mmcolor[2] * 255
							local argb = join_argb(0, r, g, b)
							settings.ui.theme = 0
							settings.ui.moonmonet_color = argb
							settings.ui.message_color = argb
							message_color = "0x" .. argbToHexWithoutAlpha(0, r, g, b)
							message_color_hex = '{' .. argbToHexWithoutAlpha(0, r, g, b) .. '}'
							MODULE.Main.msgcolor[0], MODULE.Main.msgcolor[1], MODULE.Main.msgcolor[2] = color_to_float3(settings.ui.message_color)
						end
						if imgui.RadioButtonIntPtr(u8" Custom", MODULE.Main.theme, 0) then
							moon_monet_edit()
							apply_moonmonet_theme()
							save_settings()
						end
						imgui.SameLine()
						if imgui.ColorEdit3('## COLOR1', MODULE.Main.mmcolor, imgui.ColorEditFlags.NoInputs) then
							if MODULE.Main.theme[0] == 0 then
								moon_monet_edit()
								apply_moonmonet_theme()
								save_settings()
							end
						end
					else
						if imgui.RadioButtonIntPtr(u8" Custom ", MODULE.Main.theme, 0) then
							MODULE.Main.theme[0] = settings.ui.theme
							msg('Установите библиотеку MoonMonet!')
						end
					end
					if imgui.RadioButtonIntPtr(" Dark Theme ", MODULE.Main.theme, 1) then	
						settings.ui.theme = 1
						save_settings()
						apply_dark_theme()
					end
					if imgui.RadioButtonIntPtr(" White Theme ", MODULE.Main.theme, 2) then	
						settings.ui.theme = 2
						save_settings()
						apply_white_theme()
					end
					imgui.NextColumn()
					imgui.CenterColumnText(fa.FILL_DRIP .. u8' Прозрачность')
					imgui.PushItemWidth(138 * settings.ui.dpi)
					imgui.SetCursorPosY(72 * settings.ui.dpi)
					imgui.SliderInt('##slider_helper_transparent', MODULE.Main.slider.transparent, 10, 100)
					if settings.ui.transparent ~= MODULE.Main.slider.transparent[0] then
						if imgui.CenterColumnSmallButton(fa.CIRCLE_ARROW_RIGHT .. u8' Применить ' .. fa.CIRCLE_ARROW_LEFT .. '##change_transparent') then
							settings.ui.transparent = MODULE.Main.slider.transparent[0]
							save_settings()
							if settings.ui.theme == 0 and monet_ok then
								apply_moonmonet_theme()
							elseif settings.ui.theme == 1 then
								apply_dark_theme()
							elseif settings.ui.theme == 2 then
								apply_white_theme()
							end
						end
					end
					imgui.NextColumn()
					imgui.CenterColumnText(fa.MESSAGE .. u8(' Цвет сообщений'))
					imgui.SetCursorPosX(350 * settings.ui.dpi)
					imgui.SetCursorPosY(72 * settings.ui.dpi)
					if MODULE.Main.theme[0] == 0 then
						imgui.CenterColumnText(u8('Дублирование Custom'))
						imgui.CenterColumnText(u8('Менять в Dark/White'))
					else
						if imgui.ColorEdit3('## COLOR2', MODULE.Main.msgcolor, imgui.ColorEditFlags.NoInputs) then
							local r,g,b = MODULE.Main.msgcolor[0] * 255, MODULE.Main.msgcolor[1] * 255, MODULE.Main.msgcolor[2] * 255
							local argb = join_argb(0, r, g, b)
							settings.ui.message_color = argb
							message_color = "0x" .. argbToHexWithoutAlpha(0, r, g, b)
							message_color_hex = '{' .. argbToHexWithoutAlpha(0, r, g, b) .. '}'
							save_settings()
						end
					end
					imgui.NextColumn()
					imgui.CenterColumnText(fa.MAXIMIZE .. u8' Размер')
					imgui.PushItemWidth(138 * settings.ui.dpi)
					imgui.SetCursorPosY((72 * settings.ui.dpi))
					imgui.SliderFloat('##slider_helper_size', MODULE.Main.slider.dpi, 0.5, 3)
					if settings.ui.dpi ~= tonumber(string.format('%.3f', MODULE.Main.slider.dpi[0])) then
						if imgui.CenterColumnSmallButton(fa.CIRCLE_ARROW_RIGHT .. u8' Применить ' .. fa.CIRCLE_ARROW_LEFT .. '##change_Size') then
							imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##change_size')
						end
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##change_size', _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.CenterText(u8'Вы действительно хотите изменить размер интерфейса хелпера?')
						imgui.CenterText(u8('Текущий размер ') .. settings.ui.dpi .. u8(', а выбранный новый ') .. string.format('%.3f', MODULE.Main.slider.dpi[0]))
						local size_text = (settings.ui.dpi < MODULE.Main.slider.dpi[0]) and 'большой' or 'мелкий'
						imgui.CenterColorText(imgui.ImVec4(1, 0, 0, 1), u8('Если интерфейс станет слишком ') .. u8(size_text) .. u8(', используйте /fixsize'))
						imgui.Separator()
						imgui.CenterText(u8('Если менюшки "плавают" по экрану, подбирайте другой размер'))
						imgui.Separator()
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##change_size', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							MODULE.Main.slider.dpi[0] = settings.ui.dpi
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.CIRCLE_ARROW_RIGHT .. u8' Да, изменить##change_size', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							local new_dpi = tonumber(string.format('%.3f', MODULE.Main.slider.dpi[0]))
							if IS_MOBILE and new_dpi < MONET_DPI_SCALE then
								msg('Для вашего дисплея нельзя сделать размер меньше ' .. MONET_DPI_SCALE)
								imgui.CloseCurrentPopup()
							else
								settings.ui.dpi = new_dpi
								save_settings()
								msg('Если интерфейс будет слишком ' .. size_text .. ', то используйте команду ' .. message_color_hex .. '/fixsize')
								msg('Перезагрузка скрипта для изменения размера интерфейса...')
								reload_script = true
								thisScript():reload()
							end
						end
						imgui.End()
					end 
					imgui.Columns(1)
				end
				imgui.EndChild()
				local footer_height = 35 * settings.ui.dpi
				local footer_gap = imgui.GetContentRegionAvail().y - footer_height
				if footer_gap > 0 then imgui.SetCursorPosY(imgui.GetCursorPosY() + footer_gap) end
				if imgui.BeginChild("##3settings", imgui.ImVec2(589 * settings.ui.dpi, footer_height), true) then
					if imgui.Button(fa.POWER_OFF .. u8" Отключить хелпер", imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
						msg('Хелпер приостановил свою работу до следующего входа в игру.')
						if not IS_MOBILE then
							msg('Либо используйте сочетание клавиш ' .. message_color_hex .. 'CTRL {ffffff}+ ' .. message_color_hex .. 'R{ffffff}, чтобы повторно запустить хелпер.')
						end
						reload_script = true
						thisScript():unload()
					end
					imgui.SameLine()
					if imgui.Button(fa.CLOCK_ROTATE_LEFT .. u8" Сброс данных хелпера", imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
						imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##reset_helper')
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##reset_helper', _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.CenterText(u8'Вы действительно хотите сбросить все данные хелпера?')
						imgui.Separator()
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_restore', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.CLOCK_ROTATE_LEFT .. u8' Сбросить##yes_restore', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							delete_helper_data()
						end
						imgui.End()
					end
					imgui.SameLine()
					if imgui.Button(fa.TRASH_CAN .. u8" Удалить хелпер", imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
						imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##delete_helper')
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##delete_helper', _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						change_dpi()
						imgui.CenterText(u8'Вы действительно хотите удалить Arizona&Rodina Helper?')
						imgui.CenterText(u8'Также будут удалены все настройки, команды и заметки.')
						imgui.Separator()
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_delete_helper', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.TRASH_CAN .. u8' Удалить##delete_helper', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
							delete_helper_data(true)
						end
						imgui.End()
					end
				end
				imgui.EndChild()
				imgui.EndTabItem()
			end
			imgui.EndTabBar()
		end
		imgui.End()
    end
)

imgui.OnFrame(
    function() if not MODULE.Binder.Window[0] then MODULE.INPUT.binder.active = false MODULE.INPUT.binder.sync_text = false end return MODULE.Binder.Window[0] end,
    function(player)
		local command_list = MODULE.Binder.data.command_list
		local command_ref = MODULE.Binder.data.command_ref
		if not command_list or not command_ref then
			MODULE.Binder.Window[0] = false
			return
		end
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
		imgui.SetNextWindowSize(imgui.ImVec2(600 * settings.ui.dpi, 425	* settings.ui.dpi), imgui.Cond.FirstUseEver)
		imgui.Begin(fa.PEN_TO_SQUARE .. u8' Редактирование команды /' .. MODULE.Binder.data.change_cmd, nil, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize)
		change_dpi()
		if imgui.BeginChild('##binder_edit', imgui.ImVec2(589 * settings.ui.dpi, 361 * settings.ui.dpi), true) then
			imgui.CenterText(fa.FILE_LINES .. u8' Описание команды:')
			imgui.PushItemWidth(579 * settings.ui.dpi)
			imgui.InputText("##MODULE.Binder.data.input_description", MODULE.Binder.input_description, 256)
			imgui.Separator()
			imgui.CenterText(fa.TERMINAL .. u8' Команда для использования в чате (без /):')
			imgui.PushItemWidth(579 * settings.ui.dpi)
			imgui.InputText("##MODULE.Binder.input_cmd", MODULE.Binder.input_cmd, 256)
			local cmd = ffi.string(MODULE.Binder.input_cmd)
			if cmd:sub(1,1) == '/' then
				cmd = cmd:gsub("^/+", "")
				imgui.StrCopy(MODULE.Binder.input_cmd, cmd)
			end
			imgui.Separator()
			imgui.CenterText(fa.CODE .. u8' Аргументы, которые принимает команда:')
			local args = {[1] = '{arg}', [2] = '{id}', [3] = '{id} {arg}', [4] = '{id} {number} {arg}'}
			local selected_args = args[MODULE.Binder.ComboTags[0]]
			if selected_args then
				for token in selected_args:gmatch("{[^}]+}") do
					if imgui.Button(token, imgui.ImVec2(65 * settings.ui.dpi, 24 * settings.ui.dpi)) then
						insert_to_cursor(token .. ' ', MODULE.Binder.input_text)
					end
					imgui.SameLine()
				end
			end
			imgui.PushItemWidth(581 * settings.ui.dpi - imgui.GetCursorPos().x)
	    	imgui.Combo(u8'', MODULE.Binder.ComboTags, MODULE.Binder.ImItems, #MODULE.Binder.item_list)
	 	    imgui.Separator()
	        imgui.CenterText(fa.FILE_WORD .. u8' Текстовый бинд команды:')
			local input_state = get_cursor_input_state(MODULE.Binder.input_text)
			imgui.InputTextMultiline("##text_multiple", MODULE.Binder.input_text, ffi.sizeof(MODULE.Binder.input_text), imgui.ImVec2(579 * settings.ui.dpi, 173 * settings.ui.dpi), imgui.InputTextFlags.CallbackAlways + imgui.InputTextFlags.CallbackCompletion, TextEditCallback, MODULE.Binder.input_text)
			if input_state then
				input_state.active = imgui.IsItemActive()
				if not input_state.active then input_state.sync_text = false end
			end
		end
		imgui.EndChild()
		if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##binder_cancel', imgui.ImVec2(imgui.GetMiddleButtonX(IS_MOBILE and 4 or 5), 0)) then
			if MODULE.Binder.data.is_new_command then
				for index = #command_list, 1, -1 do
					if command_list[index] == command_ref then table.remove(command_list, index); break end
				end
			end
			MODULE.Binder.data.is_new_command = false
			if MODULE.Binder.data.preview_hotkey and hotkey_ok and not IS_MOBILE then
				removeHotkeyForCommand('##BinderPreview')
				MODULE.Binder.data.preview_hotkey = false
			end
			MODULE.Binder.Window[0] = false
		end
		imgui.SameLine()
		if imgui.Button(fa.CLOCK .. u8' Задержка##binder_wait', imgui.ImVec2(imgui.GetMiddleButtonX(IS_MOBILE and 4 or 5), 0)) then
			imgui.OpenPopup(fa.CLOCK .. u8' Задержка (в секундах) '  .. fa.CLOCK)
		end
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		if imgui.BeginPopupModal(fa.CLOCK .. u8' Задержка (в секундах) ' .. fa.CLOCK, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
			imgui.PushItemWidth(250 * settings.ui.dpi)
			imgui.SliderFloat(u8'##waiting', MODULE.Binder.waiting_slider, 0.3, 10)
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##binder_wait_menu', imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
				MODULE.Binder.waiting_slider = imgui.new.float(tonumber(MODULE.Binder.data.change_waiting))
				imgui.CloseCurrentPopup()
			end
			imgui.SameLine()
			if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##binder_wait_menu', imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
				imgui.CloseCurrentPopup()
			end
			imgui.End()
		end
		imgui.SameLine()
		if imgui.Button(fa.TAGS .. u8' Теги##binder_tags', imgui.ImVec2(imgui.GetMiddleButtonX(IS_MOBILE and 4 or 5), 0)) then
			imgui.OpenPopup(fa.TAGS .. u8' Теги для использования в биндере ' .. fa.TAGS)
		end
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		if imgui.BeginPopupModal(fa.TAGS .. u8' Теги для использования в биндере ' .. fa.TAGS, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize) then
			if imgui.BeginChild("taglist", imgui.ImVec2(589 * settings.ui.dpi, 361 * settings.ui.dpi), true) then
				imgui.Columns(3, "tags_columns", true)
				imgui.Text(u8"Тег")
				imgui.NextColumn()
				imgui.Text(u8"Описание тега")
				imgui.NextColumn()
				imgui.Text(u8"Результат использования тега")
				imgui.NextColumn()
				imgui.Columns(1)
				imgui.Separator()
				imgui.BulletText(u8("Взаимодействие с биндером"))
				imgui.Separator()
				imgui.Columns(3, "tags_columns", true)
				if imgui.Selectable("{pause}") then
					insert_to_cursor("{pause}", MODULE.Binder.input_text)
					imgui.CloseCurrentPopup()
				end
				imgui.NextColumn()
				imgui.Text(u8('Поставить команду на паузу'))
				imgui.NextColumn()
				imgui.Text(u8('Менюшка паузы команды'))
				imgui.NextColumn()
				imgui.Columns(1)
				imgui.Columns(3, "tags_columns", true)
				if imgui.Selectable("{wait(5000)}") then
					insert_to_cursor("{wait(5000)}", MODULE.Binder.input_text)
					imgui.CloseCurrentPopup()
				end
				imgui.NextColumn()
				imgui.Text(u8('Принудительная задержка'))
				imgui.NextColumn()
				imgui.Text(u8('Вместо 5000 любое время в мс'))
				imgui.NextColumn()
				imgui.Columns(1)
				imgui.Columns(3, "tags_columns", true)
				if imgui.Selectable("{screenshot}") then
					insert_to_cursor("{screenshot}", MODULE.Binder.input_text)
					imgui.CloseCurrentPopup()
				end
				imgui.NextColumn()
				imgui.Text(u8('Сделать скриншот'))
				imgui.NextColumn()
				imgui.Text(IS_MOBILE and 'Pictures/Arizona Helper' or 'F8')
				imgui.NextColumn()
				imgui.Columns(1)
				local examples = get_binder_tag_examples()
				local last_category = nil
				for _, tag in ipairs(MODULE.Binder.tags) do
					if tag.category ~= last_category then
						imgui.Columns(1)
						imgui.Separator()
						imgui.BulletText(u8(tag.category))
						imgui.Separator()
						imgui.Columns(3, "tags_columns", true)
						last_category = tag.category
					end
					if imgui.Selectable("{" .. tag.key .. "}") then
						insert_to_cursor("{" .. tag.key .. "}", MODULE.Binder.input_text)
						imgui.CloseCurrentPopup()
					end
					imgui.NextColumn()
					imgui.Text(u8(tag.description))
					imgui.NextColumn()
					imgui.Text(examples[tag.key] or '')
					imgui.NextColumn()
				end
				imgui.Columns(1)
			end
			imgui.EndChild()
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then imgui.CloseCurrentPopup() end
			imgui.End()
		end
		if not IS_MOBILE then
			imgui.SameLine()
			if imgui.Button(fa.KEYBOARD .. u8' Забиндить##binder_bind', imgui.ImVec2(imgui.GetMiddleButtonX(IS_MOBILE and 4 or 5), 0)) then
				if MODULE.Binder.ComboTags[0] == 0 then
					if hotkey_ok then
						if hotkey.HotKeyIsEdit ~= nil then hotkey.HotKeyIsEdit = nil end
						imgui.OpenPopup(fa.KEYBOARD .. u8' Бинд для команды /' .. MODULE.Binder.data.change_cmd)
					else
						msg('Данная функция недоступна, у вас отсутствуют файлы библиотеки mimgui_hotkeys!')
					end
				else
					msg('Данная функция доступна только для команд "Без аргументов"')
				end
			end
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
			if imgui.BeginPopupModal(fa.KEYBOARD .. u8' Бинд для команды /' .. MODULE.Binder.data.change_cmd, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize) then
				local hotkeyObject = hotkeys["##BinderPreviewHotKey"]
				if hotkeyObject then
					imgui.CenterText(u8('Клавиша активации бинда:'))
					local calc
					if MODULE.Binder.data.change_bind == '{}' or MODULE.Binder.data.change_bind == '[]' then
						calc = imgui.CalcTextSize('< click and select keys >')
					elseif MODULE.Binder.data.change_bind == nil then
						MODULE.Binder.data.change_bind = '[]'
					else
						calc = imgui.CalcTextSize(getNameKeysFrom(MODULE.Binder.data.change_bind))
					end
					local width = imgui.GetWindowWidth()
					local temp = (calc and calc.x and calc.x / 2) or 0
					imgui.SetCursorPosX(width / 2 - temp)
					if hotkeyObject:ShowHotKey() then MODULE.Binder.data.change_bind = encodeJson(hotkeyObject:GetHotKey()) end
				else
					if not MODULE.Binder.data.change_bind then MODULE.Binder.data.change_bind = '[]' end
					hotkeys["##BinderPreviewHotKey"] = hotkey.RegisterHotKey("##BinderPreviewHotKey", false, decodeJson(MODULE.Binder.data.change_bind), function()
						-- Preview hotkeys only capture the binding; they must not execute a command.
					end)
					hotkeyObject = hotkeys["##BinderPreviewHotKey"]
					MODULE.Binder.data.preview_hotkey = true
				end
				imgui.Separator()
				if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##binder_bind_close', imgui.ImVec2(300 * settings.ui.dpi, 30 * settings.ui.dpi)) then
					if MODULE.Binder.data.preview_hotkey then
						removeHotkeyForCommand('##BinderPreview')
						MODULE.Binder.data.preview_hotkey = false
					end
					imgui.CloseCurrentPopup()
				end
				imgui.End()
			end
		end
		imgui.SameLine()
		if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##binder_save', imgui.ImVec2(imgui.GetMiddleButtonX(IS_MOBILE and 4 or 5), 0)) then	
			local cmd = ffi.string(MODULE.Binder.input_cmd)
			local desc = ffi.string(MODULE.Binder.input_description)
			local text_value = ffi.string(MODULE.Binder.input_text)
			local has_id = text_value:find("{id}")
			local has_arg = text_value:find("{arg}")
			local has_number = text_value:find("{number}")
			if cmd:find("[^%w_]") or not is_command_name_available(cmd, MODULE.Binder.data.command_ref) or cmd == '' or desc == '' or text_value == '' then
				imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Ошибка сохранения команды ' .. fa.TRIANGLE_EXCLAMATION)
			else
				local new_arg = ''
				if has_number or MODULE.Binder.ComboTags[0] == 4 then
					new_arg = '{id} {number} {arg}'
				elseif (has_id and has_arg) or MODULE.Binder.ComboTags[0] == 3 then
					new_arg = '{id} {arg}'
				elseif has_id or MODULE.Binder.ComboTags[0] == 2 then
					new_arg = '{id}'
				elseif has_arg or MODULE.Binder.ComboTags[0] == 1 then
					new_arg = '{arg}'
				else
					new_arg = ''
				end
				local new_command = u8:decode(ffi.string(MODULE.Binder.input_cmd))
				local temp_array = MODULE.Binder.data.is_new_command and modules.commands.data.personal or command_list
				if MODULE.Binder.data.is_new_command then table.insert(temp_array, command_ref) end
				for _, command in ipairs(temp_array) do
					if command == command_ref then
						if MODULE.Binder.data.preview_hotkey and hotkey_ok and not IS_MOBILE then
							removeHotkeyForCommand('##BinderPreview')
							MODULE.Binder.data.preview_hotkey = false
						end
						unregister_command(command.cmd, command)
						command.cmd = new_command
						command.arg = new_arg
						command.description = u8:decode(ffi.string(MODULE.Binder.input_description))
						command.text = u8:decode(ffi.string(MODULE.Binder.input_text)):gsub('\n', '&')
						command.bind = MODULE.Binder.data.change_bind
						command.waiting = MODULE.Binder.waiting_slider[0]
						command.enable = true
						MODULE.Binder.data.is_new_command = false
						save_module('commands')
						if command.arg == '' then
							msg('Команда ' .. message_color_hex .. '/' .. new_command .. ' {ffffff}успешно сохранена!')
						elseif command.arg == '{arg}' then
							msg('Команда ' .. message_color_hex .. '/' .. new_command .. ' [аргумент] {ffffff}успешно сохранена!')
						elseif command.arg == '{id}' then
							msg('Команда ' .. message_color_hex .. '/' .. new_command .. ' [ID игрока] {ffffff}успешно сохранена!')
						elseif command.arg == '{id} {arg}' then
							msg('Команда ' .. message_color_hex .. '/' .. new_command .. ' [ID игрока] [аргумент] {ffffff}успешно сохранена!')
						elseif command.arg == '{id} {number} {arg}' then
							msg('Команда ' .. message_color_hex .. '/' .. new_command .. ' [ID игрока] [число] [аргумент] {ffffff}успешно сохранена!')
						end
						register_command(command.cmd, command.arg, command.text, tonumber(command.waiting), command)
						if hotkey_ok and not IS_MOBILE then createHotkeyForCommand(command) end
						break
					end
				end
				MODULE.Binder.Window[0] = false
			end
		end
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Ошибка сохранения команды ' .. fa.TRIANGLE_EXCLAMATION, _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoScrollbar) then
			if ffi.string(MODULE.Binder.input_cmd):find('%W') then
				imgui.BulletText(u8" В команде можно использовать только английские буквы и цифры!")
			elseif ffi.string(MODULE.Binder.input_cmd) == '' then
				imgui.BulletText(u8" Текстовый бинд команды не может быть пустым!")
			end
			if ffi.string(MODULE.Binder.input_cmd):lower() == 'helper' then
				imgui.BulletText(u8" Команда /helper зарезервирована для меню хелпера!")
			elseif not is_command_name_available(ffi.string(MODULE.Binder.input_cmd), MODULE.Binder.data.command_ref) then
				imgui.BulletText(u8" Эта команда уже используется или зарезервирована хелпером!")
			end
			if ffi.string(MODULE.Binder.input_description) == '' then imgui.BulletText(u8" Описание команды не может быть пустым!") end
			if ffi.string(MODULE.Binder.input_text) == '' then imgui.BulletText(u8" Бинд команды не может быть пустым!") end
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##binder_error_save_close', imgui.ImVec2(400 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				imgui.CloseCurrentPopup()
			end
			imgui.End()
		end	
		imgui.End()
    end
)

imgui.OnFrame(
    function() return MODULE.Note.Window[0] end,
    function(player)
        imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
		imgui.SetNextWindowSize(imgui.ImVec2(400 * settings.ui.dpi, 300 * settings.ui.dpi), imgui.Cond.FirstUseEver)
        imgui.Begin(fa.FILE_PEN .. ' '.. MODULE.Note.show_note_name .. ' ' .. fa.FILE_PEN, MODULE.Note.Window)
        change_dpi()
		local lines = getGuiListData(MODULE.Note, MODULE.Note.show_note_text, '', function()
			local rows = {}
			for line in MODULE.Note.show_note_text:gsub("&", "\n"):gmatch("[^\r\n]+") do rows[#rows + 1] = line end
			return rows
		end)
		imgui.ClippedList(lines, function(line)
			imgui.TextUnformatted(line) 
		end)
        imgui.End()
    end
)

function iconTextFormat(item)
	if item.icon and item.icon ~= '' and fa[item.icon] then return fa[item.icon] .. ' ' .. u8(item.name) end
	return u8(item.name)
end
function render_buttons()
	for index, value in ipairs(modules.buttons.data) do
		local button_window = MODULE.Buttons.Windows[value]
		if not button_window then
			button_window = imgui.new.bool(value.enable)
			MODULE.Buttons.Windows[value] = button_window
		end
		imgui.OnFrame(
			function() return button_window[0] end,
			function(player)
				imgui.SetNextWindowPos(imgui.ImVec2(value.pos.x, value.pos.y), imgui.Cond.FirstUseEver)
				imgui.Begin("##BUTTON" .. tostring(value), button_window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoBackground + imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoScrollbar)
				change_dpi()
				if imgui.Button(iconTextFormat(value), imgui.ImVec2(value.size.x * settings.ui.dpi, value.size.y * settings.ui.dpi)) then
					sampProcessChatInput(value.action)
				end
				local posX, posY = imgui.GetWindowPos().x, imgui.GetWindowPos().y
				if posX ~= value.pos.x or posY ~= value.pos.y then
					value.pos.x = posX
					value.pos.y = posY
					save_module('buttons')
				end
				imgui.End()
			end
		)
	end
end
------------------------------------------- FRACTION GUI -------------------------------------------
ASSAINT = {
	popup_titles = {
		auto_invite = fa.PERSON_CIRCLE_CHECK .. u8' Ранг для автоинвайта ' .. fa.PERSON_CIRCLE_CHECK,
		ai = fa.ROBOT .. u8' Настройка AI генерации объявлений ' .. fa.ROBOT,
		ad_delay = fa.FILE_LINES .. u8' Настройка авторедакта с истории ' .. fa.FILE_LINES,
		heal = fa.KIT_MEDICAL .. u8' Режим лечения игроков ' .. fa.KIT_MEDICAL,
		repair = fa.GEAR .. u8' Настройка авторемонта знаков ' .. fa.GEAR,
		install = fa.GEAR .. u8' Настройка автоустановки знаков ' .. fa.GEAR,
		license = fa.FILE_LINES .. u8' Режим выдачи лицензий ' .. fa.FILE_LINES,
		camhack = u8'Клавиши свободной камеры##helper_camhack_keys',
		finkovozka = fa.SACK_DOLLAR .. u8' Настройки финковозки ' .. fa.SACK_DOLLAR,
	},
	colors = {
		vip = imgui.ImVec4(0.93, 0.79, 0.15, 1),
		free_version = imgui.ImVec4(0.28, 0.72, 0.35, 1),
		launcher_version = imgui.ImVec4(0.62, 0.40, 0.90, 1),
		vip_off = imgui.ImVec4(0.55, 0.45, 0.08, 1),
	},
	popups = {},
	headers = {u8'Функция Ассистента', u8'Описание функции', u8'Управление'},
	column_widths = {320, 150, 100},
	view_label = u8'Посмотреть',
	clicker_faction_modes = {ins = true, hospital = true, police = true, fbi = true},
}
local clicker = {
	id = 'vip.auto_clicker', scope = 'vip', key = 'auto_clicker', vip = true,
	name = 'Автоматический кликер',
	description = 'Автоматически нажимает кнопку при сборе шара.',
}
if isMode('ins') then
	clicker.name = 'Автоматический кликер (1 каб)'
	clicker.description = 'Автоматические нажатия при работе в 1-м кабинете СТК и при сборе шара.'
elseif ASSAINT.clicker_faction_modes[settings.general.fraction_type] then
	clicker.name = 'Автоматический кликер на ГРП'
	clicker.description = 'Автоматические нажатия на случайных ситуациях (ГРП) и при сборе шара.'
end
clicker.description = clicker.description .. "\n\nМОЖЕТ БЫТЬ ЗАПРЕЩЕНО НА НЕКОТОРЫХ СЕРВЕРАХ! УТОЧНЯЙТЕ В /REPORT"
ASSAINT.clicker = clicker
ASSAINT.items = {
	-- Общие настройки
	{
		id = 'general.crosshair', scope = 'general', key = 'crosshair', general = true,
		name = "Улучшенный цветной прицел", crosshair = true, action = 'Crosshair',
		description = "Цветной прицел с двумя режимами: обычный и при наведении на игрока / NPC\nДополнительно может учитывать дальность оружия для проверки попадания\nОтображает дистанцию до цели для оценки возможности стрельбы\nЕсть поддержка легендарной нашивки (+8 к дальности стрельбы)\n\nДля настройки используйте кнопку шестерёнки справа."
	},
	{
		id = 'general.scoreboard', scope = 'general', key = 'scoreboard', general = true,
		name = "Улучшенный ScoreBoard",
		description = "Заменяет оригинальный игровой ScoreBoard (TAB) на mimgui-версию."
	},
	{
		id = 'general.auto_door', scope = 'general', key = 'auto_door', general = true,
		name = "Автоматические двери",
		description = "Автоматически открывает двери, ворота и шлагбаумы рядом с вами.\nНа ПК физически нажимает клавишу 'H' (в кирилице р), поэтому не стойте долго возле них"
	},
	{
		id = 'general.camhack', scope = 'general', key = 'camhack', general = true,
		name = "Свободная камера", popup = 'camhack', changed = sync_camhack_settings,
		description = "Свободное управление камерой например для сьемок, красивых кадров и т.д."
	},
	{
		id = 'general.time_weather', scope = 'general', key = 'time_weather', general = true,
		name = "Смена времени и погоды",
		description = "Смена часа: /st [0-23]. Смена погоды: /sw [0-45], кроме 8 и 16.\nБлокировка смены времени сервером: /bt. Погоды: /bw.\nПри отключении функции эти команды недоступны.\nКоманды регистрируются при запуске хелпера."
	},
	{
		id = 'general.rp_chat', scope = 'general', key = 'rp_chat', general = true,
		name = "Культурное общение в чатах",
		description = "Ваши сообщения в чат будут отправляться с заглавной буквы и точкой в конце.\nТакже работает и в чатах: /g /b /n /s /m /do /f /fb /r /rb /j /jb /fam /al /gd"
	},
	{
		id = 'general.rp_weapon', scope = 'general', key = 'rp_weapon', general = true,
		name = "Отыгровка оружия", action = 'RPWeapon',
		description = "При использовании или скролле оружия, в чате будут видны RP-отыгровки.\nМожно выбирать определённые ганы, менять их названия и расположение\n\nДля настройки используйте кнопку шестерёнки справа."
	},
	{
		id = 'general.auto_accept_docs', scope = 'general', key = 'auto_accept_docs', vip = true,
		excluded_modes = auto_accept_docs_excluded_modes,
		name = "Автоматическая проверка документов",
		description = "Автоматически принимает документы из /offer\nТакже через RP-отыгровку проверяет их, затем возвращает."
	},
	{
		id = 'general.mention', scope = 'general', key = 'mention', general = true,
		name = "Упоминания @id @nick @all в чате",
		description = "Звуковое оповещение на пинг вашего никнейма в игровых чатах"
	},
	{
		id = 'vip.aflip_domkrat', scope = 'vip', key = 'aflip_domkrat', general = true,
		name = "Автоматический домкрат", vip = true,
		description = "Автоматически переворачивает автомобиль домкратом\nДля работы функции нужен предмет 'Домкрат' в инвентаре."
	},
	{
		id = 'vip.auto_mask', scope = 'vip', key = 'auto_mask', general = true,
		name = "Автоматическая маска", vip = true,
		description = "Если ваша маска слетает, сразу же автоматически надевает новую.\nВаш цветной клист даже не успеет появиться на карте."
	},
	ASSAINT.clicker,

	-- Функции организации
	{
		id = 'vip.auto_update_members', scope = 'vip', key = 'auto_update_members',
		name = "Автоматическое обновление /mb", vip = true, fraction = true,
		description = "Автоматически обновляет список сотрудников в /mb каждые 5 секунд."
	},
	{
		id = 'vip.auto_doklad_post', scope = 'vip', key = 'auto_doklad_post',
		name = "Автоматические доклады /post", vip = true,
		modes = {police = true, fbi = true, army = true, prison = true, hospital = true,
			lc = true, gov = true, fd = true, ins = true},
		description = "Автоматически отправляет доклад в рацию каждые 5 минут на посту.\n(вы должны начать /post, чтобы данная функция работала)"
	},

	{
		id = 'mafia.finkovozka.enable', scope = 'mafia', sub = 'finkovozka', key = 'enable', popup = 'finkovozka',
		name = "Улучшенное меню финковозки", modes = {mafia = true},
		description = "Заменяет диалог финковозки на список с балансами и расстояниями.\nПоказывает заполненность грузовика. Нажмите на бизнес, чтобы поставить метку.",
		changed = function()
			if not settings.mafia.finkovozka.enable then
				MODULE.Finkovoz.Window[0] = false
				MODULE.Finkovoz.scan = nil
				MODULE.Finkovoz.scan_requested = nil
			end
		end
	},

	{
		id = 'mafia.finkovozka.auto_route', scope = 'mafia', sub = 'finkovozka', key = 'auto_route',
		name = "Автопоиск маршрута для финковозки", vip = true, modes = {mafia = true},
		description = "В меню финковозки рассчитывает ближайший маршрут для загрузки грузовика."
	},

	-- Управление организацией
	{
		id = 'vip.auto_invite.enable', scope = 'vip', sub = 'auto_invite', key = 'enable',
		name = "Автоматический инвайт [9/10]", vip = true, rank = 9, popup = 'auto_invite',
		description = 'Автоматически инвайтит игроков, которые просят инвайт в чате.\nДля настройки выдачи ранга нажмите на шестерёнку справа от кнопки'
	},
	{
		id = 'general.auto_uninvite', scope = 'general', key = 'auto_uninvite',
		name = "Автоматический увал ПСЖ [9/10]", rank = 9,
		description = "Автоматическое увольнение сотрудников, которые просят увал ПСЖ в /r /rb /f /fb\nПример того, как это работает:\n1) Игрок пишет в /r Увольте меня по псж\n2) Скрипт отвечает: /rb Nick_Name, отправьте /rb +++ чтобы уволиться ПСЖ!\n3) Игрок отправляет /rb +++ и скрипт его увольняет по ПСЖ\n\nP.S. Если игрок флудит просьбами об увале, скрипт САМ его уволит, без +++\nP.P.S. Данная функция работает, только если вы одеты в рабочую форму."
	},

	-- Полиция и FBI
	{
		id = 'mj.auto_bodycam', scope = 'mj', key = 'auto_bodycam',
		name = "Автоматическая боди-камера", modes = {police = true, fbi = true},
		description = "Включает боди-камеру после вашего входа на сервер"
	},
	{
		id = 'mj.auto_time', scope = 'mj', key = 'auto_time',
		name = "Автоматический пробив /time", modes = {police = true, fbi = true},
		description = "Автоматически делает /time для скриншотов при важных действиях."
	},
	{
		id = 'mj.anti_screpki', scope = 'mj', key = 'anti_screpki',
		name = "Уведомление о взломе наручников", modes = {police = true, fbi = true},
		description = "Предупреждает, если игрок пытается взломать наручники скрепками."
	},
	{
		id = 'mj.auto_doklad_damage', scope = 'mj', key = 'auto_doklad_damage',
		name = "Автоматический доклад про CODE 0", modes = {police = true, fbi = true},
		description = "При получении урона отправляет доклад /r CODE 0 с указанием ника нападавшего."
	},
	{
		id = 'mj.auto_doklad_patrool', scope = 'mj', key = 'auto_doklad_patrool',
		name = "Автоматические доклады в /patrool", vip = true, modes = {police = true, fbi = true},
		description = "Автоматически отправляет доклад в рацию каждые 5 минут в патруле.\n(вы должны начать /patrool, чтобы функция работала)"
	},
	{
		id = 'mj.auto_doklad_arrest', scope = 'mj', key = 'auto_doklad_arrest',
		name = "Автоматический доклад об аресте", vip = true, modes = {police = true, fbi = true},
		description = "После завершения ареста автоматически отправляет доклад в рацию с именем арестованного."
	},
	{
		id = 'mj.auto_z_info', scope = 'mj', key = 'auto_z_info',
		name = "Таймер метки /z", vip = true, modes = {police = true, fbi = true},
		description = "Сообщает, когда истекает срок метки /z.\nЕсли игрок в зоне прорисовки, повторно отправляет /z.",
	},
	{
		id = 'mj.auto_update_wanteds', scope = 'mj', key = 'auto_update_wanteds',
		name = "Автоматическое обновление /wanteds", vip = true, modes = {police = true, fbi = true},
		description = "Автоматически обновляет список /wanteds каждые 15 секунд."
	},
	{
		id = 'mj.auto_case_documentation', scope = 'mj', key = 'auto_case_documentation',
		name = "Автоматическое заполнение расследований", vip = true, modes = {police = true, fbi = true},
		description = "Автоматически заполняет все данные в диалогах расследования убийств."
	},
	{
		id = 'mj.auto_rp_situation', scope = 'mj', key = 'auto_rp_situation',
		name = "Автоматические отыгровки на ГРП", vip = true, modes = {police = true, fbi = true},
		description = "Автоматические RP-отыгровки на Случайных Ситуациях (системных ГРП).\nВместо вас будет отыгрывать действия с завалами для получения RP point"
	},
	{
		id = 'mj.awanted', scope = 'mj', key = 'awanted',
		name = "AWANTED", vip = true, modes = {police = true, fbi = true}, sort_last = true,
		description = "Оповещает вас, если в зоне прорисовки появился преступник.\nТакже кидает на него /find и /z (если рядом)"
	},

	-- Армия и тюрьма
	{
		id = 'md.auto_doklad_damage', scope = 'md', key = 'auto_doklad_damage',
		name = "Автоматический доклад про CODE 0", modes = {army = true, prison = true},
		description = "При получении урона отправляет доклад /r CODE 0 с указанием ника нападавшего."
	},
	{
		id = 'md.auto_doklad_patrool', scope = 'md', key = 'auto_doklad_patrool',
		name = "Автоматические доклады в патруле", vip = true, modes = {army = true, prison = true},
		description = "При системном патрулировании территории с оружием в руках, делает доклады /r.\n(вы должны начать патрулирование территории, чтобы функция работала)"
	},

	-- СМИ
	{
		id = 'smi.notify_new_ads', scope = 'smi', key = 'notify_new_ads',
		name = "Звуковое оповещение об объявлениях", modes = {smi = true},
		description = "Создаёт звуковое уведомление при поступлении новых объявлений от игроков."
	},
	{
		id = 'smi.ads_buttons', scope = 'smi', key = 'ads_buttons',
		name = "Кнопки вставки текста в меню редакта", modes = {smi = true},
		description = "Кнопки с готовым текстом для вставки в строчку редактирования объявлений.\nДля применения состояния необходимо перезагрузить скрипт / перезайти в игру"
	},
	{
		id = 'smi.ads_history', scope = 'smi', key = 'ads_history',
		name = "История отредактированных объявлений", modes = {smi = true},
		description = "Сохранение в историю объявлений, которые были отредактированы лично вами.\nТаким образом, вы сможете вставлять из истории в строчку редакта."
	},
	{
		id = 'smi.auto_select_first_ad', scope = 'smi', key = 'auto_select_first_ad', vip = true,
		name = "Взятие свободных объявлений", modes = {smi = true},
		description = "В списке объяв автоматически будет выбираться первое свободное объявление.\nТаким образом, вам не нужно будет вручную выбирать объявления в том списке."
	},
	{
		id = 'smi.steal_other_ads', scope = 'smi', key = 'steal_other_ads',
		name = "Копирование чужих редактов", vip = true, modes = {smi = true},
		description = "Сохранение в историю объявлений, которые отредактировали ваши коллеги.\nТаким образом, у вас будет возможность быстрой отправки такого объявления.\n\nЕсли 2+ объявы одновременно, то функция может дать сбой и сохранит неверно!"
	},
	{
		id = 'smi.ai_generate.enable', scope = 'smi', sub = 'ai_generate', key = 'enable',
		name = "AI-генерация объявлений", vip = true, modes = {smi = true}, popup = 'ai',
		description = "Генерация редактирования объявлений с помощью AI теперь доступна в хелпере!\n\nПоддерживает 2 режима работы:\n1) По кнопке робота, в менюшке редактирования (РЕКОМЕНДУЮ)\n2) Автоматически с отправкой, без открытия менюшки редактирования.\n\nПЕРЕД ИСПОЛЬЗОВАНИЕМ ВАМ НУЖНО НАСТРОИТЬ СВОЙ Gemini API key\nMTG MODS НЕ ДАЁТ ВАМ AI-ГЕНЕРАТОР, ТОЛЬКО СВЯЗЫВАЕТ ЭТОТ СКРИПТ С GEMINI!\n\nДля настройки AI-генерации используйте кнопку шестеренки справа\n\nМОЖЕТ БЫТЬ ЗАПРЕЩЕНО НА НЕКОТОРЫХ СЕРВЕРАХ! УТОЧНЯЙТЕ В /REPORT"
	},
	{
		id = 'smi.send_from_history', scope = 'smi', key = 'send_from_history',
		name = "Авторедакт из истории объяв", vip = true, modes = {smi = true}, popup = 'ad_delay',
		description = "Автоотправка сохранённой объявы от того же игрока, если он кидает повторно.\nЛибо вставит текст объявки в строчку редактирования, если функция отключена\n\nМожно настроить свою задержку перед отправкой кнопкой шестеренки справа\n\nМОЖЕТ БЫТЬ ЗАПРЕЩЕНО НА НЕКОТОРЫХ СЕРВЕРАХ! УТОЧНЯЙТЕ В /REPORT"
	},
	{
		id = 'smi.auto_catch_ads', scope = 'smi', key = 'auto_catch_ads',
		name = "Автоматическая ловля объявлений", vip = true, modes = {smi = true},
		description = "При поступлении новой объявки прописывает /newsredak и пытается словить её.\nЕсли сразу два игрока с этой функцией, то словит тот, у кого меньше PING & PacketLoss.\n\nМОЖЕТ БЫТЬ ЗАПРЕЩЕНО НА НЕКОТОРЫХ СЕРВЕРАХ! УТОЧНЯЙТЕ В /REPORT"
	},

	-- Больница
	{id = 'mh.heal_in_chat.enable', scope = 'mh', sub = 'heal_in_chat', key = 'enable',
		name = "Хил из чата", description = "Позволяет лечить пациентов по их просьбе после нажатия кнопки подтверждения.", modes = {hospital = true}},
	{
		id = 'mh.auto_rp_situation', scope = 'mh', key = 'auto_rp_situation',
		name = "Автоматические отыгровки на ГРП", vip = true, modes = {hospital = true},
		description = "Автоматические RP-отыгровки на Случайных Ситуациях (системных ГРП).\nВместо вас будет отыгрывать действия с NPC для получения RP point\n(карета, раненые, пострадавшие, операции, морг)"
	},

	-- Лицензии
	{
		id = 'lc.auto_find_clorest_znak', scope = 'lc', key = 'auto_find_clorest_znak',
		name = "Автоматический выбор ближайшего знака", modes = {lc = true},
		description = "Автоматически выбирает ближайший дорожный знак для обслуживания."
	},
	{
		id = 'lc.auto_repair_znak.enable', scope = 'lc', sub = 'auto_repair_znak', key = 'enable',
		name = "Автоматический кликер ремонта знака", vip = true, modes = {lc = true}, popup = 'repair',
		description = "Автоматический кликер в менюшке ремонта сломанного дорожного знака."
	},
	{
		id = 'lc.auto_install_znak.enable', scope = 'lc', sub = 'auto_install_znak', key = 'enable',
		name = "Автоматический кликер установки знака", vip = true, modes = {lc = true}, popup = 'install',
		description = "Автоматический кликер в менюшке установки нового дорожного знака."
	},
	{
		id = 'lc.auto_lic.enable', scope = 'lc', sub = 'auto_lic', key = 'enable',
		name = "Автоматическая выдача лицензий", vip = true, modes = {lc = true}, popup = 'license',
		description = "Автоматически выдаёт лицензии игрокам, пока вы стоите за стойкой.\nИгроки должны написать в чат тип лицензии (часто используемые фразы) и срок.\nЕсли срок не написан, например просто \"права\", то автовыдача выдаст на 3 месяца.\n\nЕсть два режима работы автовыдачи лицензий:\n1) Без RP-отыгровки\n2) Используя RP-отыгровку\nДля смены режима используйте кнопочку шестерёнки справа\n\nМОЖЕТ БЫТЬ ЗАПРЕЩЕНО НА НЕКОТОРЫХ СЕРВЕРАХ! УТОЧНЯЙТЕ В /REPORT"
	},

	-- Правительство
	{
		id = 'gov.anti_trivoga', scope = 'gov', key = 'anti_trivoga',
		name = "Отключение тревожной кнопки", modes = {gov = true},
		description = "Убирает тревожную кнопку, которая находится на 2 этаже.\nТем самым вы не будете случайно вызывать МЮ из-за этой кнопки."
	},
	{
		id = 'gov.custom_zeks', scope = 'gov', key = 'custom_zeks',
		name = "Улученная панель /zeks", modes = {gov = true},
		description = "Выводит список заключенных на экран, чтобы не открывать каждый раз /zeks"
	},
	{
		id = 'gov.auto_update_zeks', scope = 'gov', key = 'auto_update_zeks',
		name = "Автоматическое обновление /zeks", vip = true, modes = {gov = true},
		description = "Автоматически (раз в 15 секунд) обновляет список менюшки /zeks"
	},

	-- Пожарная служба
	{
		id = 'fd.doklads.togo', scope = 'fd', sub = 'doklads', key = 'togo',
		name = "Автоматический доклад про принятие пожара", modes = {fd = true},
		description = "Автодоклад в рацию /r о принятии пожара из списка /fires и выезде к нему."
	},
	{
		id = 'fd.doklads.here', scope = 'fd', sub = 'doklads', key = 'here',
		name = "Автоматический доклад о прибытии на пожар", modes = {fd = true},
		description = "Автодоклад в рацию /r о прибытии в зону пожара."
	},
	{
		id = 'fd.doklads.fire', scope = 'fd', sub = 'doklads', key = 'fire',
		name = "Автоматический доклад про тушение пожара", vip = true, modes = {fd = true},
		description = "Автодоклад в рацию /r об устранении очагов пожара."
	},
	{
		id = 'fd.doklads.stretcher', scope = 'fd', sub = 'doklads', key = 'stretcher',
		name = "Автоматический доклад про носилки", vip = true, modes = {fd = true},
		description = "Автодоклад в рацию /r о наличии носилок в зоне пожара."
	},
	{
		id = 'fd.doklads.npc_save', scope = 'fd', sub = 'doklads', key = 'npc_save',
		name = "Автоматический доклад про пострадавшего", vip = true, modes = {fd = true},
		description = "Автодоклад в рацию /r о спасении пострадавшего в зоне пожара."
	},
	{
		id = 'fd.doklads.finished', scope = 'fd', sub = 'doklads', key = 'finished',
		name = "Автоматический доклад про завершение пожара", modes = {fd = true},
		description = "Автодоклад в рацию /r о полном завершении пожара."
	},
	{
		id = 'fd.doklads.tent', scope = 'fd', sub = 'doklads', key = 'tent',
		name = "Автоматический доклад про сбор палатки",  vip = true, modes = {fd = true},
		description = "Автодоклад в рацию /r о сборе палатки после пожара."
	},

	-- Страховая компания
	{
		id = 'ins.anti_trivoga', scope = 'ins', key = 'anti_trivoga',
		name = "Отключение тревожной кнопки", modes = {ins = true},
		description = "Убирает тревожную кнопку вызова полиции с интерьера.\nТем самым вы не будете случайно вызывать МЮ из-за этой кнопки."
	},
	{
		id = 'ins.notify_new_ticket', scope = 'ins', key = 'notify_new_ticket',
		name = "Звуковое оповещение о заявках", modes = {ins = true},
		description = "Создаёт звуковое уведомление при поступлении новых заявок на страховку"
	},
	{
		id = 'ins.auto_catch_ticket', scope = 'ins', key = 'auto_catch_ticket',
		name = "Автоматический выбор заявок", vip = true, modes = {ins = true},
		description = "Автоматически выбирает последнего игрока, подавшего заявку, в списке заявок."
	},
	{
		id = 'ins.hint_in_sort', scope = 'ins', key = 'hint_in_sort',
		name = "Подсказки конвертов (2 каб)", modes = {ins = true}, desktop = true,
		description = "Подсказки правильных конвертов при работе во 2 кабинете."
	},
	{
		id = 'ins.auto_find_game', scope = 'ins', key = 'auto_find_game',
		name = "Прохождение мини-игры (2 каб)", vip = true, modes = {ins = true},
		description = "Автоматическое прохождение мини-игры с конвертами во 2 кабинете.\n\nМОЖЕТ БЫТЬ ЗАПРЕЩЕНО НА НЕКОТОРЫХ СЕРВЕРАХ! УТОЧНЯЙТЕ В /REPORT"
	},
	{
		id = 'ins.auto_input_ticket', scope = 'ins', key = 'auto_input_ticket', vip = true,
		name = "Автоматические заполнение (3 каб)", modes = {ins = true},
		description = "Автоматическое заполнение диалогов при работе в 3 кабинете."
	},
	{
		id = 'ins.auto_clicker_step3', scope = 'ins', key = 'auto_clicker_step3',
		name = "Автоматический кликер (3 каб)", vip = true, modes = {ins = true},
		description = "Дополнение к заполнению диалогов в 3 кабинете, без него НЕ работает.\nТем самым полностью автоматизирует работу в 3 кабинете, нажимая всё за вас.\n\nМОЖЕТ БЫТЬ ЗАПРЕЩЕНО НА НЕКОТОРЫХ СЕРВЕРАХ! УТОЧНЯЙТЕ В /REPORT"
	},
}
ASSAINT.popups.finkovozka = function()
	MODULE.Finkovoz.max_input[0] = math.max(0, math.min(MODULE.Finkovoz.max_cargo, tonumber(settings.mafia.finkovozka.max) or MODULE.Finkovoz.max_cargo))

	imgui.Text(u8'Максимальное кол-во вирт для перевозки за раз:')
	imgui.PushItemWidth(110 * settings.ui.dpi)
	if imgui.InputInt(u8'до 50КК при FULL улучшении', MODULE.Finkovoz.max_input, 0, 0) then
		local value = math.max(0, math.min(MODULE.Finkovoz.max_cargo, MODULE.Finkovoz.max_input[0]))
		MODULE.Finkovoz.max_input[0] = value
		if settings.mafia.finkovozka.max ~= value then
			settings.mafia.finkovozka.max = value
			save_settings()
		end
	end

	imgui.Separator()
	if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then imgui.CloseCurrentPopup() end
end

ASSAINT.popups.camhack = function()
	local state = MODULE.CamHack
	for _, spec in ipairs(state.bind_specs) do
		local binding = state.hotkeys[spec.key]
		if binding then
			imgui.Text(u8(spec.label))
			imgui.SameLine()
			if binding:ShowHotKey() then
				state.keys[spec.key] = binding:GetHotKey()
				modules.camhack.data.binds[spec.key] = encodeJson(state.keys[spec.key])
				save_module('camhack')
			end
		end
	end
	if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then imgui.CloseCurrentPopup() end
end
for _, item in ipairs(ASSAINT.items) do
	item.sort_name = item.name:rlower():gsub('ё', 'е')
	item.label, item.description_label = u8(item.name), u8(item.description)
	item.info_label = fa.CIRCLE_INFO .. ' ' .. item.label .. ' ' .. fa.CIRCLE_INFO .. '##info_' .. item.id
	item.settings_label = ASSAINT.popup_titles[item.popup]
end
table.sort(ASSAINT.items, function(a, b)
	if (a.sort_last == true) ~= (b.sort_last == true) then return b.sort_last == true end
	if a.sort_name == b.sort_name then return a.id < b.id end
	return a.sort_name < b.sort_name
end)
function ASSAINT.get_rows(group)
	local mode, rank = settings.general.fraction_type, modules.player.data.fraction_rank_number
	local can_crosshair = memory_ok and jit.arch ~= 'arm64'
	local cache = ASSAINT.rows_cache
	if cache and cache.mode == mode and cache.rank == rank and cache.mobile == IS_MOBILE and cache.crosshair == can_crosshair then
		return cache.rows[group or 'all']
	end
	local rows = {all = {}, general = {}, faction = {}}
	for _, item in ipairs(ASSAINT.items) do
		if (not item.modes or item.modes[mode]) and (not item.rank or rank >= item.rank)
			and (not item.fraction or mode ~= 'none') and (not item.desktop or not IS_MOBILE)
			and (not item.excluded_modes or not item.excluded_modes[mode])
			and (not IS_LAUNCHER_EDITION or not item.vip) and (not item.crosshair or can_crosshair) then
			local is_general = item.general or (item == ASSAINT.clicker and not ASSAINT.clicker_faction_modes[mode])
			local tab_rows = is_general and rows.general or rows.faction
			tab_rows[#tab_rows + 1] = item
			rows.all[#rows.all + 1] = item
		end
	end
	ASSAINT.rows_cache = {mode = mode, rank = rank, mobile = IS_MOBILE, crosshair = can_crosshair, rows = rows}
	return rows[group or 'all']
end
function ASSAINT.open_popup(item, kind)
	ASSAINT.popup_item, ASSAINT.popup_kind = item, kind
	imgui.OpenPopup(kind == 'info' and item.info_label or item.settings_label)
end
function ASSAINT.render_item(item)
	local tbl = settings[item.scope]
	if item.sub then tbl = tbl and tbl[item.sub] end
	local enabled = tbl and tbl[item.key]

	imgui.Separator()
	imgui.Columns(3)
	if item.vip then
		imgui.CenterColumnColorText(enabled and ASSAINT.colors.vip or ASSAINT.colors.vip_off, fa.CROWN .. ' ' .. item.label)
	elseif enabled then
		imgui.CenterColumnText(item.label)
	else
		imgui.CenterColumnTextDisabled(item.label)
	end
	imgui.NextColumn()

	if imgui.CenterColumnSmallButton(ASSAINT.view_label .. '##info_' .. item.id) then ASSAINT.open_popup(item, 'info') end
	imgui.NextColumn()

	local clicked = draw_menu_button(imgui.CenterColumnSmallButton, not enabled,
		(enabled and fa.TOGGLE_ON or fa.TOGGLE_OFF) .. '##toggle_' .. item.id)
	if imgui.IsItemHovered() then imgui.SetTooltip(enabled and u8'Отключить' or u8'Включить') end
	if clicked then
		if item.vip and not enabled then
			send_no_vip_msg()
		else
		if tbl then
			tbl[item.key] = not tbl[item.key]
			save_settings()
			if item.changed then item.changed() end
		end
		end
	end

	local can_configure = tbl and tbl[item.key] and (item.action or ASSAINT.popups[item.popup])
	if item.popup == 'camhack' and (IS_MOBILE or not hotkey_ok) then can_configure = false end
	if not item.vip and can_configure then
		imgui.SameLine()
		if imgui.SmallButton(fa.GEAR .. '##gear_' .. item.id) then
			if item.action then
				MODULE[item.action].Window[0], MODULE.Main.Window[0] = true, false
			else
				ASSAINT.open_popup(item, 'settings')
			end
		end
		if imgui.IsItemHovered() then imgui.SetTooltip(u8'Настроить') end
	end
	imgui.Columns(1)
end
function ASSAINT.render_popup()
	local item = ASSAINT.popup_item
	if not item then return end
	local info = ASSAINT.popup_kind == 'info'
	local label = info and item.info_label or item.settings_label
	if not imgui.IsPopupOpen(label) then
		ASSAINT.popup_item = nil
		return
	end

	local flags = imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize
	if info or item.popup ~= 'camhack' then flags = flags + imgui.WindowFlags.NoScrollbar end
	if info or item.popup == 'camhack' or item.popup == 'finkovozka' or item.popup == 'ai' then flags = flags + imgui.WindowFlags.AlwaysAutoResize end
	imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
	if imgui.BeginPopupModal(label, nil, flags) then
		if info then
			change_dpi()
			imgui.TextWrapped(item.description_label)
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(500 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				imgui.CloseCurrentPopup()
			end
		else
			if item.popup == 'camhack' then change_dpi() end
			local render = ASSAINT.popups[item.popup]
			if render then
				render()
			else
				imgui.CloseCurrentPopup()
			end
		end
		imgui.EndPopup()
	end
end
function ASSAINT.render_list(id, height, group)
	if imgui.BeginChild(id, imgui.ImVec2(589 * settings.ui.dpi, height * settings.ui.dpi), true) then
		imgui.Columns(3)
		for i, label in ipairs(ASSAINT.headers) do
			imgui.CenterColumnText(label)
			imgui.SetColumnWidth(-1, ASSAINT.column_widths[i] * settings.ui.dpi)
			imgui.NextColumn()
		end
		imgui.Columns(1)
		imgui.ClippedList(ASSAINT.get_rows(group), ASSAINT.render_item)
		imgui.Separator()
		ASSAINT.render_popup()
	end
	imgui.EndChild()
end
function ASSAINT.render_history()
	if imgui.BeginChild('##ads_history_menu', imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true) then
		if modules.ads_history.data then
			if #modules.ads_history.data == 0 then
				imgui.CenterText(u8('История объявлений пуста'))
				imgui.Separator()
				imgui.CenterText(u8('Отредактированные объявления будут отображаться здесь'))
			else
				imgui.PushItemWidth(570 * settings.ui.dpi)
				imgui.InputTextWithHint(u8'##input_ads_search', u8'Поиск объявлений по нужной фразе, начинайте вводить её сюда...', MODULE.SmiEdit.input_search, 128)
				imgui.Separator()
				imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
				if imgui.BeginPopupModal(fa.CLOCK_ROTATE_LEFT .. u8' Объявление из истории отредактированных объявлений', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
					change_dpi()
					imgui.CenterText(u8(MODULE.SmiEdit.adshistory_orig))
					imgui.PushItemWidth(500 * settings.ui.dpi)
					imgui.InputTextWithHint(u8'##input_ads_my_edit', u8'Введите ваш вариант редакции данного объявления...', MODULE.SmiEdit.adshistory_input_text, 256)
					imgui.Separator()
					if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
						imgui.CloseCurrentPopup()
					end
					imgui.SameLine()
					if imgui.Button(fa.TRASH_CAN .. u8' Удалить', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
						for id, ad in ipairs(modules.ads_history.data) do
							if ad.text == MODULE.SmiEdit.adshistory_orig then
								table.remove(modules.ads_history.data, id)
								save_module('ads_history')
								msg('Объявление из истории успешно удалено!')
								break
							end
						end
						imgui.CloseCurrentPopup()
					end
					imgui.SameLine()
					if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
						local edited_text = u8:decode(ffi.string(MODULE.SmiEdit.adshistory_input_text))
						if edited_text ~= '' then
							for id, ad in ipairs(modules.ads_history.data) do
								if ad.text == MODULE.SmiEdit.adshistory_orig then
									ad.my_text = edited_text
									save_module('ads_history')
									msg('Обьявление из истории успешно изменено и сохранено!')
									break
								end
							end
							imgui.CloseCurrentPopup()
						end
					end
					imgui.EndPopup()
				end
				local input_ads_decoded = u8:decode(ffi.string(MODULE.SmiEdit.input_search))
				imgui.ClippedList(getAdHistoryGuiRows(input_ads_decoded, false), function(row)
					local id, ad = row.id, row.ad
					if imgui.Button(u8(ad.my_text .. '##' .. id), imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
						MODULE.SmiEdit.adshistory_orig = ad.text
						imgui.StrCopy(MODULE.SmiEdit.adshistory_input_text, u8(ad.my_text))
						imgui.OpenPopup(fa.CLOCK_ROTATE_LEFT .. u8' Объявление из истории отредактированных объявлений')
					end
				end)
			end
		else
			imgui.CenterText(u8('Ошибка загрузки истории объявлений, что-то сломалось'))
			imgui.Separator()
			imgui.CenterText(u8('Чтобы пофиксить, удалите файлик Ads.json, который находится по пути:'))
			imgui.TextWrapped(u8(modules.ads_history.path))
			imgui.Separator()
			imgui.CenterText(u8('Либо если вы опытный юзер, вручную откройте файл в CP1251 и исправьте ошибку'))
		end
	end
	imgui.EndChild()
end
ASSAINT.medical_fields = {
	rodina = {
		{label = '  Лечение игрока', key = 'heal',},
		{label = '  Выдача рецепта', key = 'recept'},
		{label = '  Выдача медкарты на 7 дней', key = 'med7'},
		{label = '  Выдача медкарты на 14 дней', key = 'med14'},
		{label = '  Выдача медкарты на 30 дней', key = 'med30'},
		{label = '  Выдача медкарты на 60 дней', key = 'med60'},
	},
	arizona = {
		{label = '  Лечение игрока (SA)', key = 'heal', same_line = true},
		{label = '  Лечение игрока (VC)', key = 'heal_vc'},
		{label = '  Лечение охранника (SA)', key = 'healactor', same_line = true},
		{label = '  Лечение охранника (VC)', key = 'healactor_vc'},
		{label = '  Проведение медосмотра для пилотов', key = 'medosm'},
		{label = '  Проведение медосмотра для военного билета', key = 'mticket'},
		{label = '  Проведение лечения зависимости от укропа', key = 'healbad'},
		{label = '  Выдача рецепта', key = 'recept'},
		{label = '  Выдача антибиотика', key = 'ant'},
		{label = '  Выдача медкарты на 7 дней', key = 'med7', same_line = true},
		{label = '  Выдача медкарты на 14 дней', key = 'med14'},
		{label = '  Выдача медкарты на 30 дней', key = 'med30', same_line = true},
		{label = '  Выдача медкарты на 60 дней', key = 'med60'},
	},
}
for _, fields in pairs(ASSAINT.medical_fields) do
	for _, field in ipairs(fields) do field.label = u8(field.label) end
end
function ASSAINT.render_medical_prices()
	if imgui.BeginChild('##hospital_price', imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true) then
		local med_price_fields = tonumber(getServerNumber()) > 300 and ASSAINT.medical_fields.rodina or ASSAINT.medical_fields.arizona
		for i, field in ipairs(med_price_fields) do
			imgui.PushItemWidth(65 * settings.ui.dpi)
			local buf = MODULE.MedicalPrice[field.key]
			if imgui.InputText(field.label, buf, 8) then
				local str = u8:decode(ffi.string(buf)):gsub("%D", "")
				local num = tonumber(str)
				if num then
					settings.mh.price[field.key] = num
					save_settings()
				end
			end
			if field.same_line then
				imgui.SameLine()
				imgui.SetCursorPosX((320 * settings.ui.dpi))
			else
				imgui.Separator()
			end
		end
	end
	imgui.EndChild()
end
ASSAINT.license_fields = {arizona = {}, rodina = {}}
do
	local types = {
		{name = 'Авто', key = 'avto'},
		{name = 'Мото', key = 'moto'},
		{name = 'Лодки', key = 'swim'},
		{name = 'Полеты', key = 'fly'},
		{name = 'Оружие', key = 'gun'},
		{name = 'Рыбалка', key = 'fish'},
		{name = 'Охота', key = 'hunt'},
	}
	types[#types + 1] = {name = 'Поезд', key = 'train', project = 'rodina'}
	types[#types + 1] = {name = 'Раскопки', key = 'klad', project = 'arizona'}
	types[#types + 1] = {name = 'Такси', key = 'taxi', project = 'arizona'}
	types[#types + 1] = {name = 'Механик', key = 'mexa', project = 'arizona'}
	for project, fields in pairs(ASSAINT.license_fields) do
		for _, license in ipairs(types) do
			if not license.project or license.project == project then
				for month = 1, (project == 'rodina' and 1 or 3) do
					local label = month == 1 and ' %s (месяц)' or string.format(' %%s (%d месяца)', month)
					fields[#fields + 1] = {key = license.key .. month, label = u8(string.format(label, license.name)),
						x = project == 'arizona' and month < 3 and (month == 1 and 195 or 395) or nil}
				end
			end
		end
	end
end
function ASSAINT.render_license_prices()
	if imgui.BeginChild('##license_price', imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true) then
		local fields = tonumber(getServerNumber()) > 300 and ASSAINT.license_fields.rodina or ASSAINT.license_fields.arizona
		for index, field in ipairs(fields) do
			imgui.PushItemWidth(65 * settings.ui.dpi)
			local buf = MODULE.LicensePrice[field.key]
			if imgui.InputText(field.label, buf, 9) then
				local str = u8:decode(ffi.string(buf)):gsub('%D', '')
				local value = tonumber(str)
				if value then
					settings.lc.price[field.key] = value
					save_settings()
				end
			end
			if field.x then
				imgui.SameLine()
				imgui.SetCursorPosX(field.x * settings.ui.dpi)
			elseif index ~= #fields then
				imgui.Separator()
			end
		end
	end
	imgui.EndChild()
end
ASSAINT.tabs = {
	{
		label = fa.STAR .. u8' Умный розыск',
		modes = {police = true, fbi = true},
		module = 'smart_uk',
		folder = 'SmartUK',
		title = 'Система умного розыска',
		icon = fa.STAR,
		edit = 'системы умного розыска',
		usage = 'Используйте: /sum [ID игрока]',
		download = 'умный розыск',
		save = function() save_module('smart_uk') end
	},
	{
		label = fa.TICKET .. u8' Умные штрафы',
		modes = {police = true, fbi = true},
		module = 'smart_pdd',
		folder = 'SmartPDD',
		title = 'Система умных штрафов',
		icon = fa.TICKET,
		edit = 'системы умных штрафов',
		usage = 'Используйте: /tsm [ID игрока]',
		download = 'умные штрафы',
		save = function() save_module('smart_pdd') end
	},
	{
		label = fa.STAR .. u8' Система умного продления срока',
		modes = {prison = true},
		module = 'smart_rptp',
		folder = 'SmartRPTP',
		title = 'Система умного продления срока',
		icon = fa.TICKET,
		edit = 'системы умного срока',
		usage = 'Использование: /pum [ID игрока]',
		download = 'умный срок',
		save = function() save_module('smart_rptp') end
	},
	{
		label = fa.CLOCK_ROTATE_LEFT .. u8' Управление историей объявлений',
		modes = {smi = true},
		render = ASSAINT.render_history
	},
	{
		label = fa.SACK_DOLLAR .. u8' Ценовая политика больницы',
		modes = {hospital = true},
		render = ASSAINT.render_medical_prices
	},
	{
		label = fa.SACK_DOLLAR .. u8' Ценовая политика лицензий',
		modes = {lc = true},
		render = ASSAINT.render_license_prices
	},
}
ASSAINT.faction_children = {
	police = '##mj_assist',
	fbi = '##mj_assist',
	prison = '##assist',
	smi = '##smi_assist',
	hospital = '##hospital_assist',
	lc = '##assist',
	army = '##army_assist',
	gov = '##gov_assist',
	fd = '##fd_assist',
	ins = '##ins_assist',
	ghetto = '##ghetto_assist',
	mafia = '##mafia_assist',
}
ASSAINT.general_tab = fa.GEARS .. u8' Стандартные функции'
ASSAINT.faction_tab = u8'Фракционные функции'
function ASSAINT.render()
	local mode = settings.general.fraction_type
	local faction_child = ASSAINT.faction_children[mode]
	if not faction_child then
		ASSAINT.render_list('##assist', 367)
		return
	end
	if imgui.BeginTabBar('FractinFunctions') then
		if imgui.BeginTabItem(ASSAINT.general_tab) then
			ASSAINT.render_list('##assistant_general', 338, 'general')
			imgui.EndTabItem()
		end
		if imgui.BeginTabItem(getHelperIcon() .. " " .. ASSAINT.faction_tab) then
			ASSAINT.render_list(faction_child, 338, 'faction')
			imgui.EndTabItem()
		end
		for _, tab in ipairs(ASSAINT.tabs) do
			if tab.modes[mode] and imgui.BeginTabItem(tab.label) then
				if tab.render then tab.render()
				else
					local module = modules[tab.module]
					renderSmartGUI(tab.title, tab.icon,
						'https://mtgmods.github.io/arizona-helper/' .. tab.folder .. '/' .. getServerNumber() .. '/' .. tab.folder .. '.json',
						tab.edit, module.data, tab.save, tab.usage, module.path, tab.module, tab.download)
				end
				imgui.EndTabItem()
			end
		end
		imgui.EndTabBar()
	end
end
if not isMode('none') then
	imgui.OnFrame(
		function() return MODULE.Members.Window[0] end,
		function(player)
			if #MODULE.Members.all == 0 then
				msg('Ошибка, список сотрудников пустой!')
				MODULE.Members.Window[0] = false
			elseif #MODULE.Members.all >= 16 then 
				sizeYY = 413 + 21
			else
				sizeYY = 24.5 * (#MODULE.Members.all + 1) + 21
			end
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			imgui.SetNextWindowSize(imgui.ImVec2(730 * settings.ui.dpi, sizeYY * settings.ui.dpi), imgui.Cond.FirstUseEver)
			imgui.Begin(getHelperIcon() .. " " ..  u8(MODULE.Members.info.fraction) .. " - " .. #MODULE.Members.all .. u8' сотрудников онлайн ' .. getHelperIcon(), MODULE.Members.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize)
			change_dpi()
			imgui.Columns(4)
			imgui.CenterColumnText(getUserIcon() .. u8(" Сотрудник"))
			imgui.SetColumnWidth(-1, 300 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(fa.RANKING_STAR .. u8(" Должность"))
			imgui.SetColumnWidth(-1, 230 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(fa.TRIANGLE_EXCLAMATION .. u8(" Выговоры"))
			imgui.SetColumnWidth(-1, 100 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(fa.INFO .. u8(" Инфо"))
			imgui.SetColumnWidth(-1, 100 * settings.ui.dpi)
			imgui.Columns(1)
			imgui.ClippedList(MODULE.Members.all, function(v, i)
				imgui.Separator()
				imgui.Columns(4)
				if v.working then
					imgui_RGBA = (settings.ui.theme ~= 2) and imgui.ImVec4(1, 1, 1, 1) or imgui.ImVec4(0, 0, 0, 1)
				else
					imgui_RGBA = imgui.ImVec4(1, 0.231, 0.231, 1)
				end
				local text = u8(v.nick) .. ' [' .. v.id .. ']'
				if tonumber(v.afk) then
					local afk = tonumber(v.afk)
					if afk > 0 then
						if afk < 60 then text = text .. ' [AFK ' .. afk .. 's]' else text = text .. ' [AFK ' .. math.floor(afk / 60) .. 'm]' end
					end
				end
				imgui.CenterColumnColorText(imgui_RGBA, text)
				if (imgui.IsItemClicked() and modules.player.data.fraction_rank_number >= 9) then 
					show_leader_fast_menu(v.id)
					MODULE.Members.Window[0] = false
				end
				imgui.NextColumn()
				imgui.CenterColumnText(u8(v.rank) .. ' (' .. u8(v.rank_number) .. ')')
				imgui.NextColumn()
				if tonumber(v.warns) == 0 then
					imgui.CenterColumnText(u8(v.warns .. '/3'))
				elseif tonumber(v.warns) == 1 then
					imgui.CenterColumnColorText(imgui.ImVec4(1, 1, 0.231, 1), u8(v.warns .. '/3'))
				else
					imgui.CenterColumnColorText(imgui.ImVec4(1, 0.231, 0.231, 1), u8(v.warns .. '/3'))
				end
				imgui.NextColumn()
				if v.info == '-' then
					imgui.CenterColumnText(u8(v.info))
				else
					imgui.CenterColumnColorText(imgui.ImVec4(1, 0.231, 0.231, 1), u8(v.info))
				end
				imgui.Columns(1)
			end)
			imgui.End()
		end
	)
	imgui.OnFrame(
		function() return MODULE.Premium.Window[0] end,
		function()
			local premium = MODULE.Premium
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			if imgui.Begin(fa.SACK_DOLLAR .. u8' Выдача премий сотрудникам ' .. fa.SACK_DOLLAR .. '##premium_window', premium.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize) then
				change_dpi()
				imgui.CenterText(u8'Количество средств:')
				imgui.PushItemWidth(70 * settings.ui.dpi)
				imgui.InputText(u8'на каждый ранг (от 100К до 20КК)', premium.amount, ffi.sizeof(premium.amount), imgui.InputTextFlags.CharsDecimal)
				local amount = tonumber(ffi.string(premium.amount):match('^%d+$'))
				if amount and (amount < premium.min_amount or amount > premium.max_amount) then amount = nil end
				local roster = MODULE.Members.all
				if premium.roster ~= roster then
					local counts, seen = {}, {}
					for _, member in ipairs(roster) do
						if member.working and not seen[member.id] then
							local rank = tonumber(tostring(member.rank_number):match('^%d+'))
							if rank and rank >= 1 and rank <= 9 then
								counts[rank] = (counts[rank] or 0) + 1
								seen[member.id] = true
							end
						end
					end
					for rank in pairs(premium.selected) do
						if not counts[rank] then premium.selected[rank] = nil end
					end
					premium.roster = roster
					premium.counts = counts
				end
				imgui.Separator()
				imgui.Columns(3, '##premium_ranks', false)
				imgui.SetColumnWidth(0, 70 * settings.ui.dpi)
				imgui.SetColumnWidth(1, 70 * settings.ui.dpi)
				imgui.Text(u8'Ранг')
				imgui.NextColumn()
				imgui.Text(u8'В форме')
				imgui.NextColumn()
				imgui.Text(u8'Сумма на игрока')
				imgui.NextColumn()
				local ranks = {}
				for rank = 1, 9 do
					local count = premium.counts[rank]
					if count then
						local selected = premium.selected[rank]
						local icon = selected and fa.TOGGLE_ON or fa.TOGGLE_OFF
						if draw_menu_button(imgui.SmallButton, not selected, icon .. ' ' .. rank .. '##premium_rank') then
							selected = not selected or nil
							premium.selected[rank] = selected
						end
						if selected then ranks[#ranks + 1] = rank end
					else
						imgui.TextDisabled(tostring(rank))
					end
					imgui.NextColumn()
					imgui.Text(tostring(count or 0))
					imgui.NextColumn()
					imgui.Text(amount and count and ('$%d'):format(math.floor(amount / count)) or '-')
					imgui.NextColumn()
				end
				imgui.Columns(1)
				imgui.Separator()
				imgui.CenterText(u8('Общая сумма к выдаче:'))
				imgui.CenterText(amount and ('$%d'):format(amount * #ranks) or '-')
				local function give_premium(source)
					if amount and #ranks > 0 then
						premium.Window[0] = false
						premium.sending = true
						for i, rank in ipairs(ranks) do
							sampSendChat(('/premium %d %d %d'):format(source, amount, rank))
							wait(1000)
						end
						premium.sending = false
					else
						msg('Выберите ранги и введите корректную сумму для выдачи премий!')
						play_sound()
					end
				end
				if imgui.CenterButton(u8'Выдать премии c налички (9)') then lua_thread.create(give_premium, 1) end
				if imgui.CenterButton(u8'Выдать премии c казны (10)') then lua_thread.create(give_premium, 2) end
			end
			imgui.End()
		end
	)
	imgui.OnFrame(
		function() return MODULE.GiveRank.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			imgui.Begin(getHelperIcon().." Arizona Helper " .. getHelperIcon() .. "##rank", _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
			change_dpi()
			imgui.CenterText(u8'Выберите ранг для '.. u8(sampGetPlayerNickname(MODULE.GiveRank.player_id)) .. ':')
			imgui.PushItemWidth(250 * settings.ui.dpi)
			imgui.SliderInt('', MODULE.GiveRank.number, 1, (modules.player.data.fraction_rank_number == 9) and 8 or 9)
			imgui.Separator()
			local label = ' Выдать ранг' .. ((hotkey_ok and settings.binds.action) and (' [' .. getNameKeysFrom(settings.binds.action) .. ']') or '')
			if imgui.Button(fa.USER .. u8(label), imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then MODULE.GiveRank.Window[0] = false end
			imgui.End()
		end
	)
end
function MODULE.Finkovoz.prepare(auto_route)
	local rows = {}
	for _, row in ipairs(MODULE.Finkovoz.income) do
		local catalog_entry = MODULE.Finkovoz.catalog[row.id]
		local name = catalog_entry and catalog_entry.name or ''
		rows[#rows + 1] = {
			id = row.id, label = row.id .. ' | ' .. (name ~= '' and name or u8(row.name)),
			profit = '$' .. MODULE.Finkovoz.format_amount(row.profit),
			position = catalog_entry and catalog_entry.coordinates
		}
	end
	return {rows = rows}
end
function MODULE.Finkovoz.update_recommendation(now)
	if not MODULE.Finkovoz.candidates then
		MODULE.Finkovoz.candidates = MODULE.Finkovoz.prepare()
		MODULE.Finkovoz.display = nil
	end
	if MODULE.Finkovoz.display and now - MODULE.Finkovoz.display.at < MODULE.Finkovoz.refresh_interval then return end

	local x, y, z = getCharCoordinates(PLAYER_PED)
	local origin = {x = x, y = y, z = z}
	for _, business in ipairs(MODULE.Finkovoz.candidates.rows) do
		if business.position then business.distance = MODULE.Finkovoz.distance(origin, business.position) end
	end

	MODULE.Finkovoz.display = {at = now, rows = MODULE.Finkovoz.candidates.rows}
end
if isMode('mafia') then
	imgui.OnFrame(
		function() return settings.mafia.finkovozka.enable and MODULE.Finkovoz.Window[0] end,
		function()
			local dpi = settings.ui.dpi
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			imgui.SetNextWindowSize(imgui.ImVec2(500 * dpi, 300 * dpi), imgui.Cond.FirstUseEver)
			if imgui.Begin(fa.CAR .. u8' Финковозка ' .. fa.CAR, MODULE.Finkovoz.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize) then
				change_dpi()
				if not MODULE.Finkovoz.catalog then
					MODULE.Finkovoz.catalog = {}
					local file = io.open(MODULE.Finkovoz.catalog_path, 'rb')
					if file then
						local ok, data = pcall(decodeJson, file:read('*a'))
						file:close()
						if ok and type(data) == 'table' then
							for _, entry in ipairs(data) do
								if type(entry) == 'table' and type(entry.id) == 'number' and type(entry.name) == 'string' then
									local p = entry.coordinates
									if type(p) == 'table' and type(p.x) == 'number' and type(p.y) == 'number' and type(p.z) == 'number' then
										if p.x == 0 and p.y == 0 and p.z == 0 then entry.coordinates = nil end
										MODULE.Finkovoz.catalog[entry.id] = entry
									end
								end
							end
						else
							msg('Cкачивание актуального списка бизнесов для финковозки...')
							downloadFileFromUrlToPath('https://mtgmods.github.io/arizona-helper/Finkovoz/Business.json', MODULE.Finkovoz.catalog_path)
						end
					else
						msg('Cкачивание актуального списка бизнесов для финковозки...')
						downloadFileFromUrlToPath('https://mtgmods.github.io/arizona-helper/Finkovoz/Business.json', MODULE.Finkovoz.catalog_path)
					end
					MODULE.Finkovoz.candidates, MODULE.Finkovoz.display = nil, nil
					if MODULE.Finkovoz.scan and os.time() >= MODULE.Finkovoz.scan.deadline then MODULE.Finkovoz.scan = nil end
				end

				imgui.CenterText(MODULE.Finkovoz.summary)
				imgui.SameLine()
				if imgui.SmallButton(u8'Обновить') or MODULE.Finkovoz.scan_requested then
					MODULE.Finkovoz.scan_requested = nil
					local now = os.time()
					if not MODULE.Finkovoz.scan or now >= MODULE.Finkovoz.scan.deadline then
						MODULE.Finkovoz.scan = {rows = {}, deadline = now + MODULE.Finkovoz.scan_timeout}
						sampSendChat('/mbiz')
					end
				end
				local free_space = math.max(0, settings.mafia.finkovozka.max - MODULE.Finkovoz.cargo)
				imgui.CenterText(u8'В грузовике: $' .. MODULE.Finkovoz.format_amount(MODULE.Finkovoz.cargo) .. ' / $' ..
					MODULE.Finkovoz.format_amount(settings.mafia.finkovozka.max) .. u8', можно загрузить ещё $' .. MODULE.Finkovoz.format_amount(free_space))
				imgui.Separator()

				if MODULE.Finkovoz.income then
					MODULE.Finkovoz.update_recommendation(imgui.GetTime())
					if IS_LAUNCHER_EDITION then
						imgui.TextWrapped(u8'Самый быстрый маршрут для загрузки: Недоступно в LAUNCHER EDITION')
					else
						imgui.TextWrapped(u8'Самый быстрый маршрут для загрузки: Доступно только в платной VIP версии')
					end
					if imgui.BeginChild('##finkovoz_income', imgui.ImVec2(0, 0), true) then
						imgui.Columns(3, '##finkovoz_income_columns', false)
						imgui.SetColumnWidth(0, 200 * dpi)
						imgui.SetColumnWidth(1, 150 * dpi)
						for _, label in ipairs({'Бизнес', 'Баланс финки', 'Расстояние'}) do
							imgui.Text(u8(label))
							imgui.NextColumn()
						end
						imgui.Separator()
						imgui.ClippedList(MODULE.Finkovoz.display.rows, function(row)
							if imgui.SmallButton(row.label .. '##finka_route') then
								sampSendChat('/findibiz ' .. row.id)
								MODULE.Finkovoz.Window[0] = false
							end
							imgui.NextColumn()
							imgui.Text(row.profit)
							imgui.NextColumn()
							imgui.Text(row.distance and (math.floor(row.distance) .. u8' м') or '-')
							imgui.NextColumn()
						end)
						imgui.Columns(1)
					end
					imgui.EndChild()
				end
				imgui.PopFont()
			end
			imgui.End()
		end
	)
end
if not (isMode('ghetto') or isMode('mafia')) then
	imgui.OnFrame(
		function() return MODULE.Sobes.Window[0] end,
		function(player)
			if MODULE.Sobes.player_id ~= nil and isParamSampID(MODULE.Sobes.player_id) then
				imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
				imgui.Begin(fa.PERSON_CIRCLE_CHECK..u8' Проведение собеседования с игроком ' .. u8(sampGetPlayerNickname(MODULE.Sobes.player_id)) .. ' ' .. fa.PERSON_CIRCLE_CHECK, MODULE.Sobes.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize)
				change_dpi()
				if imgui.BeginChild('sobes1', imgui.ImVec2(240 * settings.ui.dpi, 180 * settings.ui.dpi), true) then
					imgui.CenterColumnText(fa.BOOKMARK .. u8" Основное")
					imgui.Separator()
					if imgui.Button(fa.PLAY .. u8" Начать собеседование", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						lua_thread.create(function()
							sampSendChat("Здравствуйте, я " .. modules.player.data.name_surname .. " - " .. modules.player.data.fraction_rank .. ' ' .. modules.player.data.fraction_tag)
							wait(1500)
							sampSendChat("Вы пришли к нам на собеседование?")
						end)
					end
					if imgui.Button(fa.PASSPORT .. u8" Попросить документы", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						lua_thread.create(function()
							sampSendChat("Хорошо, предоставьте мне все ваши документы для проверки.")
							wait(1500)
							sampSendChat("Мне нужен ваш Паспорт, Медкарта и Лицензии.")
							wait(1500)
							sampSendChat("/n " .. sampGetPlayerNickname(MODULE.Sobes.player_id) .. ", используйте /showpass")
							wait(1500)
							sampSendChat("/n Обязательно с RP-отыгровками!")
						end)
					end
					if imgui.Button(fa.USER .. u8" Расскажите о себе", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						sampSendChat("Немного расскажите о себе.")
					end		
					if imgui.Button(fa.CHECK .. u8" Собеседование пройдено", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						sampSendChat("/todo Поздравляю! Вы успешно прошли собеседование!*улыбаясь")
					end
					if imgui.Button(fa.USER_PLUS .. u8" Пригласить в организацию", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						find_and_use_command('/invite {id}', MODULE.Sobes.player_id)
						MODULE.Sobes.Window[0] = false
					end
				end
				imgui.EndChild()
				imgui.SameLine()
				if imgui.BeginChild('sobes2', imgui.ImVec2(240 * settings.ui.dpi, 180 * settings.ui.dpi), true) then
					imgui.CenterColumnText(fa.BOOKMARK..u8" Дополнительно")
					imgui.Separator()
					if imgui.Button(fa.GLOBE .. u8" Наличие спецрации Discord", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						sampSendChat("Имеется ли у Вас спецрация Discord?")
					end
					if imgui.Button(fa.CIRCLE_QUESTION .. u8" Наличие опыта работы", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						sampSendChat("Имеется ли у Вас опыт работы в нашей сфере?")
					end
					if imgui.Button(fa.CIRCLE_QUESTION .. u8" Почему именно мы?", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						sampSendChat("Скажите, почему Вы выбрали именно нас?")
					end
					if imgui.Button(fa.CIRCLE_QUESTION .. u8" Что такое адекватность?", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						sampSendChat("Скажите, что, по-вашему, значит \"Адекватность\"?")
					end
					if imgui.Button(fa.CIRCLE_QUESTION .. u8" Что такое ДМ?", imgui.ImVec2(-1, 25 * settings.ui.dpi)) then
						sampSendChat("Скажите, как вы думаете, что такое \"ДМ\"?")
					end
				end
				imgui.EndChild()
				imgui.SameLine()
				if imgui.BeginChild('sobes3', imgui.ImVec2(150 * settings.ui.dpi, -1), true, imgui.WindowFlags.NoScrollbar) then
					imgui.CenterColumnText(fa.CIRCLE_XMARK .. u8" Отказы")
					imgui.Separator()
					local function otkaz(reason)
						lua_thread.create(function()
							MODULE.Sobes.Window[0] = false
							sampSendChat("/todo К сожалению, вы нам не подходите*с разочарованием на лице")
							wait(1500)
							sampSendChat(reason)
						end)
					end
					if imgui.Selectable(u8"Законопослушность") then otkaz("У вас плохая законопослушность.") end
					if imgui.Selectable(u8"Укропозависимость") then otkaz("Вам необходимо вылечить зависимость от укропа в любой больнице!") end
					if imgui.Selectable(u8"Активная повестка") then otkaz("У вас повестка, отслужите либо пройдите обследование в больнице.") end
					if imgui.Selectable(u8"Нет медкарты") then otkaz("У вас нет медкарты, получите её в любой больнице.") end
					if imgui.Selectable(u8"Нет военного билета") then otkaz("У вас нет военного билета!") end
					if imgui.Selectable(u8"Нет жилья") then otkaz("У вас нет жилья! Найдите себе дом/отель/трейлер.") end
					if imgui.Selectable(u8"Состоит в ЧС") then otkaz("Вы состоите в Чёрном Списке нашей организации!") end
					if imgui.Selectable(u8"Проф.непригодность") then otkaz("Вы не подходите для нашей работы по профессиональным качествам.") end
				end
				imgui.EndChild()
				imgui.End()
			else
				msg('Произошла ошибка, ID игрока недействителен!')
				MODULE.Sobes.Window[0] = false
			end
		end
	)
	imgui.OnFrame(
		function() return MODULE.Departament.Window[0] end,
		function(player)
			local function createTagPopup(tag_type, input_var, setting_key)
				imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
				if imgui.BeginPopupModal(fa.TAG .. u8' Теги организаций##'..tag_type, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
					change_dpi()
					if imgui.BeginTabBar('TabTags') then
						local function createTagTab(title, tags)
							if imgui.BeginTabItem(fa.BARS..u8' '..title..' ') then 
								local line_started = false
								for i, tag in ipairs(tags) do
									if tag ~= 'skip' then
										if line_started then imgui.SameLine() else line_started = true end
										if tags == modules.departament.data.dep_tags_custom then
											imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
											if imgui.BeginPopupModal(fa.GEAR .. u8' Выберите что именно нужно сделать ' .. fa.GEAR .. '##' .. i, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
												change_dpi()
												if imgui.ItemSelector(u8'', { u8'Использовать тег', u8'Удалить тег' }, MODULE.Departament.selector.tag, 200 * settings.ui.dpi) then
													local bool = (MODULE.Departament.selector.tag[0] ~= 2)
													if bool then
														imgui.StrCopy(input_var, u8(tag))
														modules.departament.data[setting_key] = tag
													else
														table.remove(tags, i)
													end
													save_module('departament')
													imgui.CloseCurrentPopup()
												end
												imgui.End()
											end
										end
										if imgui.Button(' ' .. u8(tag) .. ' ##' .. i) then
											if tags == modules.departament.data.dep_tags_custom then
												imgui.OpenPopup(fa.GEAR .. u8' Выберите что именно нужно сделать ' .. fa.GEAR .. '##' .. i)
											else
												imgui.StrCopy(input_var, u8(tag))
												modules.departament.data[setting_key] = tag
												save_module('departament')
												imgui.CloseCurrentPopup()
											end
										end
									else
										line_started = false
									end
								end
								imgui.Separator()
								if title:find(u8'кастом') then
									if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить тег##depAddTag', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
										imgui.OpenPopup(fa.TAG .. u8' Добавление нового тега ' .. fa.TAG .. '##'..tag_type)
									end
									imgui.SameLine()
									if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##depAddTag', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
										imgui.CloseCurrentPopup()
									end
									imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
									if imgui.BeginPopupModal(fa.TAG .. u8' Добавление нового тега ' .. fa.TAG .. '##'..tag_type, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
										imgui.CenterText(u8('Если нужен переход на следующую'))
										imgui.CenterText(u8('строку, вместо тега укажите skip'))
										imgui.PushItemWidth(215 * settings.ui.dpi)
										imgui.InputText('##MODULE.Departament.new_tag', MODULE.Departament.new_tag, 32)
										if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##dep_add_tag'..tag_type, 
											imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
											imgui.CloseCurrentPopup()
										end
										imgui.SameLine()
										if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##dep_add_tag'..tag_type, 
											imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
											table.insert(modules.departament.data.dep_tags_custom, u8:decode(ffi.string(MODULE.Departament.new_tag)))
											save_module('departament')
											imgui.CloseCurrentPopup()
										end
										imgui.End()
									end
								end
								imgui.EndTabItem()
							end
						end
						createTagTab(u8'Стандартные теги (ru)', modules.departament.data.dep_tags)
						createTagTab(u8'Стандартные теги (en)', modules.departament.data.dep_tags_en)
						createTagTab(u8'Ваши кастомные теги', modules.departament.data.dep_tags_custom)
						imgui.EndTabBar()
					end
					imgui.End()
				end
			end
			local function createFrequencyPopup()
				imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
				if imgui.BeginPopupModal(fa.WALKIE_TALKIE .. u8' Частота для использования рации /d', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
					imgui.SetWindowSizeVec2(imgui.ImVec2(400 * settings.ui.dpi, 180 * settings.ui.dpi))
					change_dpi()
					local line_started = false
					for i, tag in ipairs(modules.departament.data.dep_fms) do
						if tag ~= 'skip' then
							if line_started then imgui.SameLine() else line_started = true end
							imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
							if imgui.BeginPopupModal(fa.GEAR .. u8' Выберите что именно нужно сделать ' .. fa.GEAR .. '##' .. i, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
								change_dpi()
								if imgui.ItemSelector(u8'', { u8'Использовать частоту', u8'Удалить частоту' }, MODULE.Departament.selector.fm, 200 * settings.ui.dpi) then
									local bool = (MODULE.Departament.selector.fm[0] ~= 2)
									if bool then
										imgui.StrCopy(MODULE.Departament.fm, u8(tag))
										modules.departament.data.dep_fm = u8:decode(ffi.string(MODULE.Departament.fm))
									else
										table.remove(modules.departament.data.dep_fms, i)
									end
									save_module('departament')
									imgui.CloseCurrentPopup()
								end
								imgui.End()
							end
							if imgui.Button(' ' .. u8(tag) .. ' ##' .. i) then
								imgui.OpenPopup(fa.GEAR .. u8' Выберите что именно нужно сделать ' .. fa.GEAR .. '##' .. i)
							end
						else
							line_started = false
						end
					end
					
					imgui.Separator()
					if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить частоту', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
						imgui.OpenPopup(fa.TAG .. u8' Добавление новой частоты##2')
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(fa.TAG .. u8' Добавление новой частоты##2', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoScrollbar) then
						imgui.CenterText(u8('Если нужен переход на следующую'))
						imgui.CenterText(u8('строку, вместо частоты укажите skip'))
						imgui.PushItemWidth(215 * settings.ui.dpi)
						imgui.InputText('##MODULE.Departament.new_tag', MODULE.Departament.new_tag, 32)
						imgui.Separator()
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then 
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
							table.insert(modules.departament.data.dep_fms, u8:decode(ffi.string(MODULE.Departament.new_tag)))
							save_module('departament')
							imgui.CloseCurrentPopup()
						end
						imgui.End()
					end
					imgui.SameLine()
					if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
						imgui.CloseCurrentPopup()
					end
					imgui.End()
				end
			end
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
			imgui.Begin(fa.WALKIE_TALKIE .. u8" Рация департамента " .. fa.WALKIE_TALKIE, MODULE.Departament.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar)
			change_dpi()
			if imgui.BeginChild('##2', imgui.ImVec2(500 * settings.ui.dpi, 190 * settings.ui.dpi), true) then
				imgui.Columns(3)
				imgui.CenterColumnText(u8('Ваш тег:'))
				imgui.PushItemWidth(155 * settings.ui.dpi)
				if imgui.InputText('##MODULE.Departament.tag1', MODULE.Departament.tag1, 32) then
					modules.departament.data.dep_tag1 = u8:decode(ffi.string(MODULE.Departament.tag1))
					save_module('departament')
				end
				if imgui.CenterColumnButton(u8('Выбрать тег##1')) then imgui.OpenPopup(fa.TAG .. u8' Теги организаций##1') end
				createTagPopup('1', MODULE.Departament.tag1, 'dep_tag1')
				
				imgui.NextColumn()
				imgui.CenterColumnText(u8('Частота рации:'))
				imgui.PushItemWidth(155 * settings.ui.dpi)
				if imgui.InputText('##MODULE.Departament.fm', MODULE.Departament.fm, 32) then
					modules.departament.data.dep_fm = u8:decode(ffi.string(MODULE.Departament.fm))
					save_module('departament')
				end
				if imgui.CenterColumnButton(u8('Выбрать частоту##1')) then
					imgui.OpenPopup(fa.WALKIE_TALKIE .. u8' Частота для использования рации /d')
				end
				createFrequencyPopup()
				imgui.NextColumn()
				imgui.CenterColumnText(u8('Тег получателя:'))
				imgui.PushItemWidth(155 * settings.ui.dpi)
				if imgui.InputText('##MODULE.Departament.tag2', MODULE.Departament.tag2, 32) then
					modules.departament.data.dep_tag2 = u8:decode(ffi.string(MODULE.Departament.tag2))
					save_module('departament')
				end
				if imgui.CenterColumnButton(u8('Выбрать тег##2')) then imgui.OpenPopup(fa.TAG .. u8' Теги организаций##2') end
				createTagPopup('2', MODULE.Departament.tag2, 'dep_tag2')
				imgui.Columns(1)
				imgui.Separator()
				imgui.CenterText(u8('Текст:'))
				imgui.PushItemWidth(405 * settings.ui.dpi)
				imgui.InputText(u8'##dep_input_text', MODULE.Departament.text, 256)
				imgui.SameLine()
				if imgui.Button(u8' Отправить ') then
					local tag1 = modules.departament.data.anti_skobki and u8:decode(ffi.string(MODULE.Departament.tag1)):gsub("[%[%]]", "") or u8:decode(ffi.string(MODULE.Departament.tag1))
					local tag2 = modules.departament.data.anti_skobki and u8:decode(ffi.string(MODULE.Departament.tag2)):gsub("[%[%]]", "") or u8:decode(ffi.string(MODULE.Departament.tag2))
					sampSendChat('/d ' .. tag1 .. ' ' .. u8:decode(ffi.string(MODULE.Departament.fm)) .. ' ' .. tag2 .. ': ' .. u8:decode(ffi.string(MODULE.Departament.text)))
				end
				local tag1 = ffi.string(MODULE.Departament.tag1)
				local tag2 = ffi.string(MODULE.Departament.tag2)
				local fm = ffi.string(MODULE.Departament.fm)
				local text = ffi.string(MODULE.Departament.text)
				if modules.departament.data.anti_skobki then
					tag1 = tag1:gsub("[%[%]]", "")
					tag2 = tag2:gsub("[%[%]]", "")
				end
				local preview_text = ('/d ' .. tag1 .. ' ' .. fm .. ' ' .. tag2 .. ': ' .. text)
				imgui.CenterText(preview_text)
				imgui.Separator()
				if imgui.Checkbox(u8(' Отключить использование символов [] (скобок) в тегах организаций'), MODULE.Departament.checkbox.anti_skobki) then
					modules.departament.data.anti_skobki = MODULE.Departament.checkbox.anti_skobki[0]
					save_module('departament')
				end
			end
			imgui.EndChild()
			imgui.End()
		end
	)
	imgui.OnFrame(
		function() return MODULE.Post.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(settings.windows_pos.post_menu.x, settings.windows_pos.post_menu.y), imgui.Cond.FirstUseEver)
			imgui.Begin(getHelperIcon() .. u8" Arizona Helper " .. getHelperIcon() .. '##post_info_menu', MODULE.Post.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize )
			change_dpi()
			safery_disable_cursor(player)
			if MODULE.Post.active then
				imgui.Text(fa.MAP_LOCATION_DOT .. u8(' Пост: ') .. u8(MODULE.Binder.tag.get_post_name()))
				imgui.Text(fa.CLOCK .. u8(' Время на посту: ') .. u8(MODULE.Binder.tag.get_post_time()))
				imgui.Text(fa.CIRCLE_INFO .. u8(' Состояние: ') .. u8(MODULE.Binder.tag.get_post_code()))
				imgui.SameLine()
				if imgui.SmallButton(fa.GEAR) then imgui.OpenPopup(fa.BUILDING_SHIELD .. u8(' Arizona Helper##post_select_code')) end
				imgui.Separator()
				if imgui.Button(fa.WALKIE_TALKIE .. u8(' Доклад##post'), imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					sampProcessChatInput('/doklad_post')
				end
				imgui.SameLine()
				if imgui.Button(fa.CIRCLE_STOP .. u8(' Конец##post'), imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) and can_run_binder_command() then
					sampProcessChatInput('/doklad_post_stop')
					MODULE.Post.Window[0] = false
					MODULE.Post.active = false
					MODULE.Post.start_time = 0
					MODULE.Post.current_time = 0
					MODULE.Post.code = 'CODE 4'
					MODULE.Post.ComboCode[0] = 5
				end
			else
				player.HideCursor = false
				imgui.PushItemWidth(200 * settings.ui.dpi)
				if imgui.InputTextWithHint(u8'##post_name', u8('Укажите название вашего поста'), MODULE.Post.input, 256) then
					MODULE.Post.name = u8:decode(ffi.string(MODULE.Post.input))
				end
				imgui.Text(fa.CIRCLE_INFO .. u8(' Состояние: ') .. u8(MODULE.Binder.tag.get_post_code()))
				imgui.SameLine()
				if imgui.SmallButton(fa.GEAR) then imgui.OpenPopup(fa.BUILDING_SHIELD .. u8(' Arizona Helper##post_select_code')) end
				imgui.Separator()
				if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##post', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
					MODULE.Post.Window[0] = false
				end
				imgui.SameLine()
				if imgui.Button(fa.WALKIE_TALKIE .. u8' Заступить##post', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
					MODULE.Post.time = 0
					MODULE.Post.start_time = os.time()
					MODULE.Post.last_doklad_interval = 0
					MODULE.Post.active = true
					sampProcessChatInput('/doklad_post_start')
					imgui.CloseCurrentPopup()
				end
			end
			if imgui.BeginPopup(fa.BUILDING_SHIELD .. u8(' Arizona Helper##post_select_code'), _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize  ) then
				change_dpi()
				player.HideCursor = false 
				imgui.PushItemWidth(150 * settings.ui.dpi)
				if imgui.Combo('##post_code', MODULE.Post.ComboCode, MODULE.Patrool.ImItemsCode, #MODULE.Post.codes) then
					MODULE.Post.code = MODULE.Post.codes[MODULE.Post.ComboCode[0] + 1]
					imgui.CloseCurrentPopup()
				end
				imgui.EndPopup()
			end
			local posX, posY = imgui.GetWindowPos().x, imgui.GetWindowPos().y
			if posX ~= settings.windows_pos.post_menu.x or posY ~= settings.windows_pos.post_menu.y then
				settings.windows_pos.post_menu = {x = posX, y = posY}
				save_settings()
			end
			imgui.End()
		end
	)
end
if isMode('police') or isMode('fbi') or isMode('prison') then
	function get_updated_at(data)
		for index, value in ipairs(data) do
			if value.name == '##updated_at' then return os.date("%d.%m.%Y %H:%M", value.updated_at) end
		end
		return nil
	end
	function set_updated_at(data, module, timestamp)
		for index, value in ipairs(data) do
			if value.name == '##updated_at' then
				value.updated_at = timestamp
				save_module(module)
				return
			end
		end
		table.insert(data, {name = '##updated_at', updated_at = timestamp})
		save_module(module)
	end
	function getSmartGuiChapters(module, input)
		local cache = module.gui_list_cache
		if not cache or cache.source ~= module.data then
			cache = {source = module.data, chapters = {}}
			for chapter_index, chapter in ipairs(module.data) do
				if chapter.item then
					local rows = {}
					for index, item in ipairs(chapter.item) do
						if type(item.text) == 'string' then
							local text = split_text_into_lines(item.text, 85)
							local _, breaks = text:gsub('\n', '')
							rows[#rows + 1] = {index = index, item = item, search = item.text:rupper(),
								label = u8(text), lines = text == '' and 0 or breaks + 1}
						end
					end
					cache.chapters[#cache.chapters + 1] = {index = chapter_index,
						label = u8(chapter.name), items = rows}
				end
			end
			module.gui_list_cache = cache
		end
		if cache.input ~= input then
			local filter, chapters = input:rupper(), {}
			for _, chapter in ipairs(cache.chapters) do
				local rows = {}
				for _, row in ipairs(chapter.items) do
					if filter == '' or row.search:find(filter, 1, true) then rows[#rows + 1] = row end
				end
				if #rows > 0 then
					chapters[#chapters + 1] = {index = chapter.index,
						label = chapter.label, items = rows}
				end
			end
			cache.input, cache.filtered = input, chapters
		end
		return cache.filtered
	end
	function renderSmartGUI(title, icon, downloadPath, editPopupTitle, data, saveFunction, usageText, pathDisplay, download_file_name, download_item)
		if imgui.BeginChild('##smart'..title, imgui.ImVec2(589 * settings.ui.dpi, 338 * settings.ui.dpi), true, imgui.WindowFlags.NoScrollbar) then
			if #data ~= 0 then
				imgui.CenterColorText(imgui.ImVec4(0, 1, 0, 1), u8("Активно - ") .. u8(usageText))
			else
				imgui.CenterColorText(imgui.ImVec4(1, 0.231, 0.231, 1), u8("Неактивно - Загрузите ") .. u8(download_item) .. u8(" из облака или заполните вручную"))
			end
			imgui.Separator()
			local updated_at = get_updated_at(data)
			if updated_at then imgui.CenterText(u8("Последнее обновление " .. editPopupTitle .. ": ") .. get_updated_at(data)) end
			imgui.SetCursorPosY(90 * settings.ui.dpi)
			imgui.SetCursorPosX(220 * settings.ui.dpi)
			if imgui.Button(fa.DOWNLOAD .. (#data ~= 0 and u8' Обновить из облака 'or u8' Загрузить из облака ') .. fa.DOWNLOAD .. '##smart'..title) then
				_G['download_'..title:lower()] = true
				download_file = download_file_name
				downloadFileFromUrlToPath(downloadPath, pathDisplay)
				imgui.OpenPopup(fa.CIRCLE_INFO .. u8' Оповещение ' .. fa.CIRCLE_INFO .. '##downloadsmart'..title)
			end
			imgui.CenterText(u8'Данные из облака устарели или неактуальны?')
			imgui.CenterText(u8'Сообщите SMART-редакторам на нашем Discord-сервере.')
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
			if imgui.BeginPopupModal(fa.CIRCLE_INFO .. u8' Оповещение ' .. fa.CIRCLE_INFO .. '##downloadsmart'..title, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
				if _G['download_'..title:lower()] then
					change_dpi()
					imgui.CenterText(u8'Идёт скачивание ' .. u8(editPopupTitle) .. u8' для сервера ' .. u8(getServerName(getServerNumber())) .. " [" .. getServerNumber() .. ']')
					imgui.CenterText(u8'После успешной загрузки окно автоматически закроется и вы увидите сообщение в чате')
					imgui.Separator()
					imgui.CenterText(u8'Если прошло больше 10 секунд и ничего не происходит, то произошла ошибка загрузки')
					imgui.CenterText(u8'Что можно сделать в случае ошибки:')
					imgui.CenterText(u8'1) Заполнить данные вручную, нажав кнопку «Отредактировать»')
					imgui.CenterText(u8'2) Скачать из облака JSON-файл вручную и поместить его по пути:')
					if #pathDisplay > 98 then
						local first_part = pathDisplay:sub(1, 98)
						local second_part = pathDisplay:sub(99, #pathDisplay)
						imgui.CenterText(u8(first_part))
						imgui.CenterText(u8(second_part))
					else
						imgui.CenterText(u8(pathDisplay))
					end
					imgui.Separator()
				else
					MODULE.Main.Window[0] = false
					imgui.CloseCurrentPopup()
				end
				if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##close_smart' .. title, imgui.ImVec2(300 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					imgui.CloseCurrentPopup()
				end
				imgui.SameLine()
				if imgui.Button(fa.GLOBE .. u8' Открыть облако##open_web_smart' .. title, imgui.ImVec2(300 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					openLink("https://github.com/MTGMODS/arizona-helper")
					openLink(downloadPath)
					imgui.CloseCurrentPopup()
					MODULE.Main.Window[0] = false
				end
				imgui.EndPopup()
			end
			imgui.SetCursorPosY(220 * settings.ui.dpi)
			imgui.SetCursorPosX(200 * settings.ui.dpi)
			if imgui.Button(fa.PEN_TO_SQUARE .. u8' Отредактировать вручную ' .. fa.PEN_TO_SQUARE .. '##smart'..title) then
				imgui.OpenPopup(icon .. ' ' .. u8(title) .. ' ' .. icon .. '##smart'..title)
			end
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
			if imgui.BeginPopupModal(icon .. ' ' .. u8(title) .. ' ' .. icon .. '##smart'..title, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
				change_dpi()
				if imgui.BeginChild('##smart'..title..'edit', imgui.ImVec2(589 * settings.ui.dpi, 368 * settings.ui.dpi), true) then
					for chapter_index, chapter in ipairs(data) do
						if chapter.name ~= '##updated_at' then
							imgui.Columns(2)
							imgui.Text("> " .. u8(chapter.name))
							imgui.SetColumnWidth(-1, 515 * settings.ui.dpi)
							imgui.NextColumn()
							if imgui.Button(fa.PEN_TO_SQUARE .. '##' .. title .. chapter_index) then
								imgui.OpenPopup(u8(chapter.name).. '##' .. title .. chapter_index)
							end
							imgui.SameLine()
							if imgui.Button(fa.TRASH_CAN .. '##' .. title .. chapter_index) then
								imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##' .. title .. chapter_index)
							end
							imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
							if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##' .. title .. chapter_index, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
								change_dpi()
								imgui.CenterText(u8'Вы действительно хотите удалить раздел?')
								if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##cancel_delete_item_smart' .. chapter_index, imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
									imgui.CloseCurrentPopup()
								end
								imgui.SameLine()
								if imgui.Button(fa.TRASH_CAN .. u8' Удалить##delete_item_smart' .. chapter_index, imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
									table.remove(data, chapter_index)
									set_updated_at(data, download_file_name, os.time())
									saveFunction()
									imgui.CloseCurrentPopup()
								end
								imgui.End()
							end
							imgui.SetColumnWidth(-1, 100 * settings.ui.dpi)
							imgui.Columns(1)
							imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
							if imgui.BeginPopupModal(u8(chapter.name).. '##' .. title .. chapter_index, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
								change_dpi()
								if imgui.BeginChild('##smart'..title..'edititem', imgui.ImVec2(589 * settings.ui.dpi, 368 * settings.ui.dpi), true) then
									if chapter.item then
										for index, item in ipairs(chapter.item) do
											imgui.Columns(2)
											imgui.Text("> " .. u8(item.text))
											imgui.SetColumnWidth(-1, 515 * settings.ui.dpi)
											imgui.NextColumn()
											if imgui.Button(fa.PEN_TO_SQUARE .. '##' .. chapter_index .. '##' .. title .. index) then
												_G['input_'..title:lower()..'_text'] = imgui.new.char[8192](u8(item.text))
												_G['input_'..title:lower()..'_value'] = imgui.new.char[256](u8(item[title:find('умного') and 'lvl' or 'amount']))
												_G['input_'..title:lower()..'_reason'] = imgui.new.char[512](u8(item.reason))
												imgui.OpenPopup(u8("Редактирование подпункта##") .. title .. chapter.name .. index .. chapter_index)
											end
											imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
											if imgui.BeginPopupModal(u8("Редактирование подпункта##") .. title .. chapter.name .. index .. chapter_index, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
												change_dpi()
												if imgui.BeginChild('##smart'..title..'edititeminput', imgui.ImVec2(489 * settings.ui.dpi, 150 * settings.ui.dpi), true) then    
													imgui.CenterText(u8'Название подпункта:')
													imgui.PushItemWidth(478 * settings.ui.dpi)
													imgui.InputText(u8'##input_'..title:lower()..'_text', _G['input_'..title:lower()..'_text'], 8192)
													if title == 'Система умного розыска' then
														imgui.CenterText(u8'Уровень розыска для выдачи (от 1 до 6):')
													elseif title == 'Система умных штрафов' then
														imgui.CenterText(u8'Сумма штрафа (цифры без каких-либо символов):')
													elseif title == 'Система умного продления срока' then
														imgui.CenterText(u8'Уровень срока для выдачи (от 1 до 10):')
													end
													imgui.PushItemWidth(478 * settings.ui.dpi)
													imgui.InputText(u8'##input_'..title:lower()..'_value', _G['input_'..title:lower()..'_value'], 256)
													imgui.CenterText(u8'Причина:')
													imgui.PushItemWidth(478 * settings.ui.dpi)
													imgui.InputText(u8'##input_'..title:lower()..'_reason', _G['input_'..title:lower()..'_reason'], 512)
												end
												imgui.EndChild()
												if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##canceledititem', imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
													imgui.CloseCurrentPopup()
												end
												imgui.SameLine()
												if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##saveedititem', imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
													local text = u8:decode(ffi.string(_G['input_'..title:lower()..'_text']))
													local value = u8:decode(ffi.string(_G['input_'..title:lower()..'_value']))
													local reason = u8:decode(ffi.string(_G['input_'..title:lower()..'_reason']))
													local isValid = false
													if title == 'Система умного розыска' then
														isValid = value ~= '' and not value:find('%D') and tonumber(value) >= 1 and tonumber(value) <= 6 and text ~= '' and reason ~= ''
													elseif title == 'Система умных штрафов' then
														isValid = value ~= '' and value:find('%d') and not value:find('%D') and text ~= '' and reason ~= ''
													elseif title == 'Система умного продления срока' then
														isValid = value ~= '' and not value:find('%D') and tonumber(value) >= 1 and tonumber(value) <= 10 and text ~= '' and reason ~= ''
													end
													if isValid then
														item.text = text
														item[title:find('умного') and 'lvl' or 'amount'] = value
														item.reason = reason
														saveFunction()
														set_updated_at(data, download_file_name, os.time())
														imgui.CloseCurrentPopup()
													else
														msg('Ошибка в указанных данных, исправьте!')
													end
												end
												imgui.EndPopup()
											end
											imgui.SameLine()
											if imgui.Button(fa.TRASH_CAN .. '##' .. chapter_index .. '##' .. title .. index) then
												imgui.OpenPopup(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##' .. title .. chapter_index .. '##' .. index)
											end
											imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
											if imgui.BeginPopupModal(fa.TRIANGLE_EXCLAMATION .. u8' Предупреждение ' .. fa.TRIANGLE_EXCLAMATION .. '##' .. title .. chapter_index .. '##' .. index, _, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
												change_dpi()
												imgui.CenterText(u8'Вы действительно хотите удалить подпункт?')
												imgui.Separator()
												if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##canceldeleteitem', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
													imgui.CloseCurrentPopup()
												end
												imgui.SameLine()
												if imgui.Button(fa.TRASH_CAN .. u8' Удалить##yesdeleteitem', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
													table.remove(chapter.item, index)
													saveFunction()
													set_updated_at(data, download_file_name, os.time())
													imgui.CloseCurrentPopup()
												end
												imgui.End()
											end
											imgui.SetColumnWidth(-1, 100 * settings.ui.dpi)
											imgui.Columns(1)
											imgui.Separator()
										end
									end
								end
								imgui.EndChild()
								if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить новый подпункт##smart_add_subitem' .. chapter_index, imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
									_G['input_'..title:lower()..'_text'] = imgui.new.char[8192](u8(''))
									_G['input_'..title:lower()..'_value'] = imgui.new.char[256](u8(''))
									_G['input_'..title:lower()..'_reason'] = imgui.new.char[512](u8(''))
									imgui.OpenPopup(fa.CIRCLE_PLUS .. u8(' Добавление нового подпункта ') .. fa.CIRCLE_PLUS .. '##smart_add_subitem' .. chapter_index)
								end
								imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
								if imgui.BeginPopupModal(fa.CIRCLE_PLUS .. u8(' Добавление нового подпункта ') .. fa.CIRCLE_PLUS .. '##smart_add_subitem' .. chapter_index, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
									if imgui.BeginChild('##smart'..title..'edititeminput', imgui.ImVec2(489 * settings.ui.dpi, 150 * settings.ui.dpi), true) then   
										change_dpi() 
										imgui.CenterText(u8'Название подпункта:')
										imgui.PushItemWidth(478 * settings.ui.dpi)
										imgui.InputText(u8'##input_'..title:lower()..'_text', _G['input_'..title:lower()..'_text'], 8192)
										if title == 'Система умного розыска' then
											imgui.CenterText(u8'Уровень розыска для выдачи (от 1 до 6):')
										elseif title == 'Система умных штрафов' then
											imgui.CenterText(u8'Сумма штрафа (цифры без каких-либо символов):')
										elseif title == 'Система умного продления срока' then
											imgui.CenterText(u8'Уровень срока для выдачи (от 1 до 10):')
										end
										imgui.PushItemWidth(478 * settings.ui.dpi)
										imgui.InputText(u8'##input_'..title:lower()..'_value', _G['input_'..title:lower()..'_value'], 256)
										imgui.CenterText(u8'Причина:')
										imgui.PushItemWidth(478 * settings.ui.dpi)
										imgui.InputText(u8'##input_'..title:lower()..'_reason', _G['input_'..title:lower()..'_reason'], 512)
									end
									imgui.EndChild()
									if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##' .. chapter_index .. title, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
										imgui.CloseCurrentPopup()
									end
									imgui.SameLine()
									if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить##' .. chapter_index .. title, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
										local text = u8:decode(ffi.string(_G['input_'..title:lower()..'_text']))
										local value = u8:decode(ffi.string(_G['input_'..title:lower()..'_value']))
										local reason = u8:decode(ffi.string(_G['input_'..title:lower()..'_reason']))
										local isValid = false
										if title == 'Система умного розыска' then
											isValid = value ~= '' and not value:find('%D') and tonumber(value) >= 1 and tonumber(value) <= 6 and text ~= '' and reason ~= ''
										elseif title == 'Система умных штрафов' then
											isValid = value ~= '' and value:find('%d') and not value:find('%D') and text ~= '' and reason ~= ''
										elseif title == 'Система умного продления срока' then
											isValid = value ~= '' and not value:find('%D') and tonumber(value) >= 1 and tonumber(value) <= 10 and text ~= '' and reason ~= ''
										end
										if isValid then
											table.insert(chapter.item, {text = text, [title:find('умного') and 'lvl' or 'amount'] = value, reason = reason})
											saveFunction()
											set_updated_at(data, download_file_name, os.time())
											imgui.CloseCurrentPopup()
										else
											msg('Ошибка в указанных данных, исправьте!')
										end
									end
									imgui.EndPopup()
								end
								imgui.SameLine()
								if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##close' .. chapter_index .. title, imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
									imgui.CloseCurrentPopup()
								end
								imgui.EndPopup()
							end
							imgui.Separator()
						end
					end
				end
				imgui.EndChild()
					if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить раздел##smart_add' .. title, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
						_G['input_'..title:lower()..'_name'] = imgui.new.char[512](u8(''))
						imgui.OpenPopup(u8'Добавление нового раздела')
					end
					imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
					if imgui.BeginPopupModal(u8'Добавление нового раздела', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
						imgui.PushItemWidth(400 * settings.ui.dpi)
						imgui.InputTextWithHint(u8'##input_'..title:lower()..'_name', u8("Введите название нового раздела..."), _G['input_'..title:lower()..'_name'], 512)
						if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена##smart_add' .. title, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
							imgui.CloseCurrentPopup()
						end
						imgui.SameLine()
						if imgui.Button(fa.CIRCLE_PLUS .. u8' Добавить##smart_add' .. title, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
							local temp = u8:decode(ffi.string(_G['input_'..title:lower()..'_name']))
							table.insert(data, {name = temp, item = {}})
							saveFunction()
							set_updated_at(data, download_file_name, os.time())
							imgui.CloseCurrentPopup()
						end
						imgui.EndPopup()
					end
					imgui.SameLine()
					if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть##smart_close' .. title, imgui.ImVec2(imgui.GetMiddleButtonX(2), 0)) then
						imgui.CloseCurrentPopup()
					end
					imgui.EndPopup()
			end
			imgui.CenterText(u8'Если данные для вашего сервера отсутствуют')
			imgui.CenterText(u8'Для продвинутых пользователей')
		end
		imgui.EndChild()
	end
end
local function register_smart_menu(menu, module, options)
	local selected
	local search_id = '##input_' .. options.id
	local search_hint = u8'Поиск статей (подпунктов) в главах (пунктах)'
	local popup_id = fa.TRIANGLE_EXCLAMATION .. options.confirm .. fa.TRIANGLE_EXCLAMATION .. '##smart_confirm_' .. options.id
	local cancel_label = fa.CIRCLE_XMARK .. u8' Отмена##' .. options.id
	local left_align, center_align = imgui.ImVec2(0, 0.5), imgui.ImVec2(0.5, 0.5)
	local hover_color = imgui.ImVec4(1, 0, 0, 0.65)
	imgui.OnFrame(
		function()
			if not menu.Window[0] then selected = nil end
			return menu.Window[0]
		end,
		function()
			local dpi = settings.ui.dpi
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, center_align)
			imgui.SetNextWindowSize(imgui.ImVec2(600 * dpi, 413 * dpi), imgui.Cond.FirstUseEver)
			imgui.Begin(options.title, menu.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize)
			change_dpi()
			local player_id = menu.player_id
			local valid = module.data and isParamSampID(player_id)
			if not valid then
				msg(options.error)
				menu.Window[0] = false
			else
				imgui.PushItemWidth(580 * dpi)
				imgui.InputTextWithHint(search_id, search_hint, menu.input, 128)
				imgui.PopItemWidth()
				imgui.Separator()
				local input = u8:decode(ffi.string(menu.input))
				local width, style = imgui.GetMiddleButtonX(1), imgui.GetStyle()
				for _, chapter in ipairs(getSmartGuiChapters(module, input)) do
					if imgui.CollapsingHeader(chapter.label .. '##smart_chapter_' .. chapter.index) then
						style.ButtonTextAlign = left_align
						imgui.PushStyleColor(imgui.Col.ButtonHovered, hover_color)
						for _, row in ipairs(chapter.items) do
							local label = (options.prefix or '') .. row.label .. '##' .. chapter.index .. '_' .. row.index
							if imgui.Button(label, imgui.ImVec2(width, 25 * row.lines * dpi)) then
								selected = {item = row.item, player_id = player_id, data = module.data}
								imgui.OpenPopup(popup_id)
							end
						end
						imgui.PopStyleColor()
						style.ButtonTextAlign = center_align
					end
				end
			end

			if selected then
				imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, center_align)
				if imgui.BeginPopupModal(popup_id, nil, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
					if not valid or selected.player_id ~= player_id or selected.data ~= module.data then
						selected = nil
						imgui.CloseCurrentPopup()
					else
						local item = selected.item
						local value = item[options.field]
						imgui.Text(fa.USER .. u8' Игрок: ' .. u8(sampGetPlayerNickname(player_id)) .. '[' .. player_id .. ']')
						imgui.Text(options.value_label .. value)
						imgui.Text(options.reason_label .. u8(item.reason))
						imgui.Separator()
						local button_size = imgui.ImVec2(options.button_width * dpi, 25 * dpi)
						local close = imgui.Button(cancel_label, button_size)
						for _, action in ipairs(options.actions) do
							imgui.SameLine()
							if imgui.Button(action.label, button_size) then
								menu.Window[0] = false
								find_and_use_command(action.command, player_id .. ' ' .. value .. (options.extra_arg or ' ') .. item.reason)
								close = true
							end
						end
						if close then
							selected = nil
							imgui.CloseCurrentPopup()
						end
					end
					imgui.EndPopup()
				else
					selected = nil
				end
			end
			imgui.End()
		end
	)
end
if isMode('prison') then
	register_smart_menu(MODULE.PumMenu, modules.smart_rptp, {
		id = 'pum',
		title = fa.STAR .. u8' Умная выдача повышенного срока ' .. fa.STAR .. '##pum_menu',
		confirm = u8' Перепроверьте данные перед повышением срока ',
		error = 'Произошла ошибка умного срока (нет данных либо игрок офнулся)!',
		field = 'lvl',
		value_label = fa.STAR .. u8' Уровень срока: ',
		reason_label = fa.COMMENT .. u8' Причина повышения срока: ',
		button_width = 200,
		extra_arg = ' 2 ',
		actions = {
			{label = fa.STAR .. u8' Повысить срок##pum', command = '/punish {id} {number} 2 {arg}'},
		},
	})
end
if isMode('police') or isMode('fbi') then
	imgui.OnFrame(
		function() return MODULE.Patrool.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(settings.windows_pos.patrool_menu.x, settings.windows_pos.patrool_menu.y), imgui.Cond.FirstUseEver)
			imgui.Begin(getHelperIcon() .. u8" Arizona Helper " .. getHelperIcon() .. '##patrool_info_menu', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize )
			change_dpi()
			safery_disable_cursor(player)
			if MODULE.Patrool.active then
				imgui.Text(fa.CLOCK .. u8(' Время патрулирования: ') .. u8(MODULE.Binder.tag.get_patrool_time()))
				imgui.Text(fa.CIRCLE_INFO .. u8(' Ваша маркировка: ') .. u8(MODULE.Binder.tag.get_patrool_mark()))
				imgui.Text(fa.CIRCLE_INFO .. u8(' Ваше состояние: ') .. u8(MODULE.Binder.tag.get_patrool_code()))
				imgui.SameLine()
				if imgui.SmallButton(fa.GEAR) then imgui.OpenPopup(fa.BUILDING_SHIELD .. u8(' Arizona Helper##patrool_select_code')) end
				imgui.Separator()
				if imgui.Button(fa.WALKIE_TALKIE .. u8(' Доклад'), imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					sampProcessChatInput('/doklad_patrool_doklad')
				end
				imgui.SameLine()
				if imgui.Button(fa.CIRCLE_STOP .. u8(' Завершить'), imgui.ImVec2(100 * settings.ui.dpi, 25 * settings.ui.dpi)) and can_run_binder_command() then
					sampProcessChatInput('/doklad_patrool_stop')
					MODULE.Patrool.Window[0] = false
					MODULE.Patrool.active = false
					MODULE.Patrool.start_time = 0
					MODULE.Patrool.current_time = 0
					MODULE.Patrool.code = 'CODE 4'
					MODULE.Patrool.ComboCode[0] = 5
				end
			else
				player.HideCursor = false	
				imgui.CenterText(u8('Настройка данных перед началом патруля:'))
				imgui.Separator()
				imgui.Text(fa.CIRCLE_INFO .. u8(' Ваша маркировка: '))
				imgui.SameLine()
				imgui.PushItemWidth(150 * settings.ui.dpi)
				imgui.Combo('##patrool_mark', MODULE.Patrool.ComboMark, MODULE.Patrool.ImItemsMark, #MODULE.Patrool.marks)
				imgui.Separator()
				imgui.Text(fa.CIRCLE_INFO .. u8(' Ваше состояние: '))
				imgui.SameLine()
				imgui.PushItemWidth(150 * settings.ui.dpi)
				if imgui.Combo('##patrool_code', MODULE.Patrool.ComboCode, MODULE.Patrool.ImItemsCode, #MODULE.Patrool.codes) then
					MODULE.Patrool.code = MODULE.Patrool.codes[MODULE.Patrool.ComboCode[0] + 1]
				end
				imgui.Separator()
				local units = MODULE.Binder.tag.get_car_units()
				imgui.Text(fa.CIRCLE_INFO .. u8(' Напарники: ') .. u8(units ~= '' and units or 'Нет'))
				imgui.Separator()
				if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена ', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
					MODULE.Patrool.Window[0] = false
				end
				imgui.SameLine()
				if imgui.Button(fa.WALKIE_TALKIE .. u8' Начать патруль', imgui.ImVec2(imgui.GetMiddleButtonX(2), 25 * settings.ui.dpi)) then
					MODULE.Patrool.time = 0
					MODULE.Patrool.start_time = os.time()
					MODULE.Patrool.last_doklad_interval = 0
					MODULE.Patrool.active = true
					sampProcessChatInput('/doklad_patrool_start')
					imgui.CloseCurrentPopup()
				end
			end
			if imgui.BeginPopup(fa.BUILDING_SHIELD .. u8(' Arizona Helper##patrool_select_code'), _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize  ) then
				change_dpi()
				player.HideCursor = false 
				imgui.PushItemWidth(150 * settings.ui.dpi)
				if imgui.Combo('##patrool_code', MODULE.Patrool.ComboCode, MODULE.Patrool.ImItemsCode, #MODULE.Patrool.codes) then
					MODULE.Patrool.code = MODULE.Patrool.codes[MODULE.Patrool.ComboCode[0] + 1]
					imgui.CloseCurrentPopup()
				end
				imgui.EndPopup()
			end
			local posX, posY = imgui.GetWindowPos().x, imgui.GetWindowPos().y
			if posX ~= settings.windows_pos.patrool_menu.x or posY ~= settings.windows_pos.patrool_menu.y then
				settings.windows_pos.patrool_menu = {x = posX, y = posY}
				save_settings()
			end
			imgui.End()
		end
	)
	imgui.OnFrame(
		function() return MODULE.Wanted.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(settings.windows_pos.wanteds_menu.x, settings.windows_pos.wanteds_menu.y), imgui.Cond.FirstUseEver)
			imgui.SetNextWindowSizeConstraints(imgui.ImVec2(0, 0), imgui.ImVec2(sizeX, sizeY * 0.75))
			imgui.Begin(fa.STAR .. u8" Список преступников (всего " .. #MODULE.Wanted.all .. u8') ' .. fa.STAR, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
			change_dpi()
			
			if tonumber(#MODULE.Wanted.all) == 0 then 
				msg('Сейчас на сервере нет игроков с розыском!')
				MODULE.Wanted.Window[0] = false
			end

			safery_disable_cursor(player)
			if not IS_LAUNCHER_EDITION and settings.mj.auto_update_wanteds then
				local text_time_wait = tostring(15 - tonumber(MODULE.Wanted.updwanteds.time))
				if tonumber(text_time_wait) < 10 then text_time_wait = '0' .. text_time_wait end
				imgui.Text(u8('Обновление списка преступников будет через ') .. tostring(text_time_wait) .. u8(' секунд'))
				imgui.Separator()
			else
				if imgui.Button(u8'Обновить список преступников', imgui.ImVec2(340 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					MODULE.Wanted.Window[0] = false
					if not IS_LAUNCHER_EDITION then msg('Вы можете включить автообновление списка /wanteds в /helper - Ассистент') end
					sampProcessChatInput('/wanteds')
				end
				imgui.Separator()
			end	
			imgui.Columns(3)
			imgui.CenterColumnText(u8("Никнейм"))
			imgui.SetColumnWidth(-1, 200 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(u8("Розыск"))
			imgui.SetColumnWidth(-1, 65 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(u8("Расстояние"))
			imgui.SetColumnWidth(-1, 80 * settings.ui.dpi)
			imgui.Columns(1)
			imgui.ClippedList(MODULE.Wanted.all, function(v, i)
				imgui.Separator()
				imgui.Columns(3)
				if sampGetPlayerColor(v.id) == 368966908 then
					imgui_RGBA = (settings.ui.theme ~= 2) and imgui.ImVec4(1, 1, 1, 1) or imgui.ImVec4(0, 0, 0, 1)
					imgui.CenterColumnColorText(imgui_RGBA, u8(v.nick) .. ' [' .. v.id .. ']')
				else
					local rgbNormalized = argbToRgbNormalized(sampGetPlayerColor(v.id))
					local imgui_RGBA = imgui.ImVec4(rgbNormalized[1], rgbNormalized[2], rgbNormalized[3], 1)
					imgui.CenterColumnColorText(imgui_RGBA, u8(v.nick) .. ' [' .. v.id .. ']')
				end
				if imgui.IsItemClicked() and not v.dist:find('В интерьере') then sampSendChat('/pursuit ' .. v.id) end
				imgui.NextColumn()
				imgui.CenterColumnText(u8(v.lvl) .. ' ' .. fa.STAR)
				imgui.NextColumn()
				imgui.CenterColumnText(u8(v.dist))
				imgui.NextColumn()
				imgui.Columns(1)
			end)
			local posX, posY = imgui.GetWindowPos().x, imgui.GetWindowPos().y
			if posX ~= settings.windows_pos.wanteds_menu.x or posY ~= settings.windows_pos.wanteds_menu.y then
				settings.windows_pos.wanteds_menu = {x = posX, y = posY}
				save_settings()
			end
			imgui.End()
		end
	)
	register_smart_menu(MODULE.SumMenu, modules.smart_uk, {
		id = 'sum',
		title = fa.STAR .. u8' Умная выдача розыска ' .. fa.STAR .. '##sum_menu',
		confirm = u8' Перепроверьте данные перед выдачей розыска ',
		error = 'Произошла ошибка умного розыска (нет данных либо игрок офнулся)!',
		field = 'lvl',
		value_label = fa.STAR .. u8' Уровень розыска: ',
		reason_label = fa.COMMENT .. u8' Причина выдачи розыска: ',
		button_width = 150,
		prefix = '> ',
		actions = {
			{label = fa.WALKIE_TALKIE .. u8' Запросить розыск##sum', command = 'Прошу обьявить в розыск %{number%} степени дело N%{id%}%. Причина%: %{arg%}'},
			{label = fa.STAR .. u8' Выдать розыск ' .. (isMode('fbi') and '[4+]' or '[5+]'), command = '/su {id} {number} {arg}'},
		},
	})
	register_smart_menu(MODULE.TsmMenu, modules.smart_pdd, {
		id = 'tsm',
		title = fa.TICKET .. u8' Умная выдача штрафов ' .. fa.TICKET .. '##tsm_menu',
		confirm = u8' Перепроверьте данные перед выдачей штрафа ',
		error = 'Произошла ошибка умных штрафов (нет данных либо игрок офнулся)!',
		field = 'amount',
		value_label = fa.MONEY_CHECK_DOLLAR .. u8' Сумма штрафа: ',
		reason_label = fa.COMMENT .. u8' Причина выдачи штрафа: ',
		button_width = 200,
		actions = {
			{label = fa.TICKET .. u8' Выписать штраф##tsm', command = 'ticket {id}'},
		},
	})
end
if isMode('hospital') then
	imgui.OnFrame(
		function() return MODULE.MedCard.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			imgui.Begin(fa.HOSPITAL.." Arizona Helper " .. fa.HOSPITAL .. "##medcard", _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
			change_dpi()
			imgui.CenterText(u8'Срок действия медкарты:')
			if imgui.RadioButtonIntPtr(u8" 7 дней ##0",MODULE.MedCard.days,0) then MODULE.MedCard.days[0] = 0 end
			if imgui.RadioButtonIntPtr(u8" 14 дней ##1",MODULE.MedCard.days,1) then MODULE.MedCard.days[0] = 1 end
			if imgui.RadioButtonIntPtr(u8" 30 дней ##2",MODULE.MedCard.days,2) then MODULE.MedCard.days[0] = 2 end
			if imgui.RadioButtonIntPtr(u8" 60 дней ##3",MODULE.MedCard.days,3) then MODULE.MedCard.days[0] = 3 end
			imgui.Separator()
			imgui.CenterText(u8'Статус здоровья пациента:')
			if imgui.RadioButtonIntPtr(u8" Не определен ##0", MODULE.MedCard.status,0) then MODULE.MedCard.status[0] = 0 end
			if imgui.RadioButtonIntPtr(u8" Психически нездоров ##1", MODULE.MedCard.status,1) then MODULE.MedCard.status[0] = 1 end
			if imgui.RadioButtonIntPtr(u8" Наблюдаются отклонения ##2", MODULE.MedCard.status,2) then MODULE.MedCard.status[0] = 2 end
			if imgui.RadioButtonIntPtr(u8" Полностью здоров ##3", MODULE.MedCard.status,3) then MODULE.MedCard.status[0] = 3 end
			imgui.Separator()
			local label = ' Выдать ' .. ((hotkey_ok and settings.binds.action) and ('[' .. getNameKeysFrom(settings.binds.action) .. ']') or 'медкарту')
			if imgui.Button(fa.ID_CARD_CLIP .. u8(label), imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then MODULE.MedCard.Window[0] = false end
			imgui.End()
		end
	)
	imgui.OnFrame(
		function() return MODULE.Recept.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			imgui.Begin(fa.HOSPITAL.." Arizona Helper " .. fa.HOSPITAL .. "##recept", _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
			change_dpi()
			imgui.CenterText(u8'Количество рецептов для выдачи:')
			imgui.PushItemWidth(250 * settings.ui.dpi)
			imgui.SliderInt('', MODULE.Recept.recepts, 1, 5)
			imgui.Separator()
			local label = ' Выдать ' .. ((hotkey_ok and settings.binds.action) and ('[' .. getNameKeysFrom(settings.binds.action) .. ']') or 'рецепты')
			if imgui.Button(fa.CAPSULES .. u8(label), imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then MODULE.Recept.Window[0] = false end
			imgui.End()
		end
	)
	imgui.OnFrame(
		function() return MODULE.Antibiotik.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			imgui.Begin(fa.HOSPITAL.." Arizona Helper " .. fa.HOSPITAL .. "##ant", _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
			change_dpi()
			imgui.CenterText(u8'Количество антибиотиков для выдачи:')
			imgui.PushItemWidth(250 * settings.ui.dpi)
			imgui.SliderInt('', MODULE.Antibiotik.ants, 1, 20)
			imgui.Separator()
			local label = ' Выдать ' .. ((hotkey_ok and settings.binds.action) and ('[' .. getNameKeysFrom(settings.binds.action) .. ']') or 'антибиотики')
			if imgui.Button(fa.CAPSULES .. u8(label), imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then MODULE.Antibiotik.Window[0] = false end
			imgui.End()
		end
	)
	imgui.OnFrame(
		function() return MODULE.HealChat.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 8.5, sizeY / 1.9), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			imgui.Begin(fa.HOSPITAL.." Arizona Helper " .. fa.HOSPITAL .. "##fast_heal", MODULE.HealChat.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoTitleBar +  imgui.WindowFlags.AlwaysAutoResize )
			change_dpi()
			if imgui.Button(fa.KIT_MEDICAL..u8' Вылечить '.. u8(sampGetPlayerNickname(MODULE.HealChat.player_id))) then
				find_and_use_command("/heal {id}", MODULE.HealChat.player_id)
				MODULE.HealChat.bool = false
				MODULE.HealChat.player_id = nil
				MODULE.HealChat.Window[0] = false
			end
			imgui.End()
		end
	)
end
if isMode('smi') then
	imgui.OnFrame(
		function()
		if not MODULE.SmiEdit.Window[0] then
			MODULE.INPUT.smi.active = false
			MODULE.INPUT.smi.sync_text = false
		end
		return MODULE.SmiEdit.Window[0]
	end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
			local size_window_y = settings.smi.ads_buttons and 301.5 or 137
			imgui.SetNextWindowSize(imgui.ImVec2(600 * settings.ui.dpi, size_window_y * settings.ui.dpi), imgui.Cond.FirstUseEver)
			imgui.Begin(getHelperIcon() .. u8" Arizona Helper " .. getHelperIcon() .. '##MODULE.SmiEdit.Window', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar )
			change_dpi()
			imgui.Text(fa.CIRCLE_INFO .. u8" Объявление подал игрок: " .. u8(MODULE.SmiEdit.ad_from) .. '[' .. MODULE.SmiEdit.ad_from_id .. ']')
			imgui.Text(fa.CIRCLE_INFO .. u8" Текст: " .. (u8(MODULE.SmiEdit.ad_message)))
			imgui.SameLine()
			if imgui.SmallButton(fa.CIRCLE_ARROW_RIGHT) then set_cursor_input_text(MODULE.SmiEdit.input_edit_text, u8(MODULE.SmiEdit.ad_message)) end
			if imgui.IsItemHovered() then imgui.SetTooltip(u8'Перенести текст в поле для редакта') end
			imgui.Separator()
			local window_size = imgui.GetWindowSize()
			local size_item_width = 135
			imgui.PushItemWidth(window_size.x - size_item_width * settings.ui.dpi)
			local input_state = get_cursor_input_state(MODULE.SmiEdit.input_edit_text)
			imgui.InputTextWithHint(
				"##smi_edit_ad",
				u8"Отредактируйте объявление либо введите причину для отклонения",
				MODULE.SmiEdit.input_edit_text,
				ffi.sizeof(MODULE.SmiEdit.input_edit_text),
				imgui.InputTextFlags.CallbackAlways + imgui.InputTextFlags.CallbackCompletion,
				TextEditCallback,
				MODULE.SmiEdit.input_edit_text
			)
			if input_state then
				input_state.active = imgui.IsItemActive()
				if not input_state.active then input_state.sync_text = false end
			end
			imgui.SameLine()
			if imgui.Button(fa.DELETE_LEFT, imgui.ImVec2(27 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				backspace_at_cursor(MODULE.SmiEdit.input_edit_text)
			end
			imgui.SameLine()
			if imgui.Button(fa.TRASH_CAN, imgui.ImVec2(25 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				set_cursor_input_text(MODULE.SmiEdit.input_edit_text, '')
			end
			if not IS_LAUNCHER_EDITION then
				imgui.SameLine()
				if imgui.Button(fa.ROBOT, imgui.ImVec2(26 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					send_no_vip_msg()
				end
				if imgui.IsItemHovered() then imgui.SetTooltip(u8'AI-генерация') end
			end
			
			imgui.SameLine()
			if imgui.Button(fa.CLOCK_ROTATE_LEFT, imgui.ImVec2(25 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				imgui.OpenPopup(fa.CLOCK_ROTATE_LEFT .. u8' История объявлений')
			end
			if imgui.IsItemHovered() then imgui.SetTooltip(u8'История объявлений') end
			imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
			if imgui.BeginPopupModal(fa.CLOCK_ROTATE_LEFT .. u8' История объявлений', _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar) then
				imgui.SetWindowSizeVec2(imgui.ImVec2(610 * settings.ui.dpi, 350 * settings.ui.dpi))
				if imgui.BeginChild('##99999999', imgui.ImVec2(600 * settings.ui.dpi, 285 * settings.ui.dpi), true) then	
					change_dpi()
					if modules.ads_history.data then 
						if #modules.ads_history.data == 0 then
							imgui.CenterText(u8('История объявлений пуста'))
							imgui.CenterText(u8('Отредактированные объявления будут отображаться здесь'))
						else
							imgui.PushItemWidth(579 * settings.ui.dpi)
							imgui.InputTextWithHint(u8'##input_ads_search', u8'Поиск объявлений по нужной фразе, начинайте вводить её сюда...', MODULE.SmiEdit.input_search, 128)
							imgui.Separator()
							local input_ads_decoded = u8:decode(ffi.string(MODULE.SmiEdit.input_search))
							imgui.ClippedList(getAdHistoryGuiRows(input_ads_decoded, true), function(row)
								local id, text = row.id, row.ad.my_text
								if imgui.Button(u8(text .. '##' .. id), imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
									set_cursor_input_text(MODULE.SmiEdit.input_edit_text, u8(text))
									imgui.CloseCurrentPopup()
								end
							end)
						end
					else
						imgui.CenterText(u8('Ошибка загрузки истории объявлений, что-то сломалось'))
						imgui.Separator()
						imgui.CenterText(u8('Чтобы пофиксить, удалите файлик Ads.json, который находится по пути:'))
						imgui.TextWrapped(u8(modules.ads_history.path))
						imgui.Separator()
						imgui.CenterText(u8('Либо если вы опытный юзер, вручную откройте файл в CP1251 и исправьте ошибку'))
					end
				end
				imgui.EndChild()
				if imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
					imgui.CloseCurrentPopup()
				end
				imgui.EndPopup()
			end
			imgui.Separator()
			if settings.smi.ads_buttons then
				local smi_groups = {
					{
						id = "##1",
						width = 105,
						per_row = 1,
						items = {
							"Куплю",
							"Продам",
							"Обменяю",
							"Сдам в аренду",
							"Арендую",
						}
					},
					{
						id = "##2",
						width = 150,
						per_row = 4,
						items = {
							-- Аксессуары, скины
							"а/с", "о/п", "и/т", "р/с", 
							-- Транспорт
							"а/м", "м/ц", "г/ф", "в/т",
							"с/м", "в/с", "л/д", "н/з",
							-- Прочее
							"б/з", "п/м", "л/о", "д/т", 
							"п/т", "м/ф", "ч/д", "в/о", 
						}
					},
					{
						id = "##3",
						width = 70,
						per_row = 1,
						items = {
							"Жильё",
							"Локации",
							"Марки",
							"Бизнесы",
							"Наборы",
						}
					},
					{
						id = "##4",
						width = 90,
						per_row = 1,
						items = {
							"Цена:",
							"Цена за шт:",
							"Договорная",
							"Бюджет:",
							"Свободный",
						}
					},
					{
						id = "##5",
						width = 100,
						per_row = 3,
						items = {
							"1","2","3",
							"4","5","6",
							"7","8","9",
							".","0", ',',
							"с гравировкой +"
						}
					},
					{
						id = "##6",
						width = 50,
						per_row = 1,
						items = {"$", '"', "тыс.", "млн", "млрд"}
					}
				}
				for gi, group in ipairs(smi_groups) do
					if imgui.BeginChild(group.id, imgui.ImVec2(group.width * settings.ui.dpi, 155 * settings.ui.dpi), true) then
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.CAR .. u8" Марки транспорта " .. fa.CAR, nil, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoMove) then
							imgui.PushItemWidth(200 * settings.ui.dpi)
							imgui.InputTextWithHint(u8(''), u8('Ищите нужную вам модель...'), MODULE.SmiEdit.input_search, 64)
							imgui.Separator()
							local input_decoded = u8:decode(ffi.string(MODULE.SmiEdit.input_search)):rlower()
							if imgui.BeginChild("veh_list", imgui.ImVec2(200 * settings.ui.dpi, 150 * settings.ui.dpi), true) then
								local vehicles = getGuiListData(modules.vehicles, modules.vehicles.byId, input_decoded, function()
									local rows = {}
									for id, name in pairs(modules.vehicles.byId) do
										if input_decoded == '' or name:rlower():find(input_decoded, 1, true) then
											rows[#rows + 1] = {id = id, name = name}
										end
									end
									return rows
								end)
								imgui.ClippedList(vehicles, function(vehicle)
									local id, name = vehicle.id, vehicle.name
									if imgui.Selectable(u8(name) .. "##vehicle_" .. id) then
										insert_to_cursor('"' .. u8(name) .. '" ', MODULE.SmiEdit.input_edit_text)
										imgui.CloseCurrentPopup()
									end
								end)
							end
							imgui.EndChild()
							if imgui.Button(fa.CIRCLE_XMARK .. u8(" Закрыть"), imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.EndPopup()
						end
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.BUILDING .. u8" Наборы в организации/семьи " .. fa.BUILDING, nil, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoMove) then
							local orgs = {
								'Проходит собеседование в организацию "". Ждём в холле',
								'Идёт набор в футбольный клуб "". Ждём на территории клуба',
								'Проходит собеседование в корпорацию "". Просьба связаться',
								'Ищу своих дальних родственников. Просьба связаться',
								'Развитая семья "" ищет дальних родственников. Просьба связаться',
								'Семья "" ищет дальних родственников. Просьба связаться',
							}
							for id, text in pairs(orgs) do
								if imgui.Selectable(u8(text)) then
									set_cursor_input_text(MODULE.SmiEdit.input_edit_text, u8(text))
									imgui.CloseCurrentPopup()
								end
							end
							imgui.Separator()
							if imgui.Button(fa.CIRCLE_XMARK .. u8(" Закрыть"), imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.EndPopup()
						end
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.HOUSE .. u8" Жильё " .. fa.HOUSE, nil, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoMove) then
							local houses = {
								'дом в',
								'дом с подвалом в',
								'дом с гаражом в',
								'дом с гаражом и подвалом в',
								'дом на колёсах',
								'квартиру в'
							}
							for id, text in pairs(houses) do
								if imgui.Selectable(u8(text)) then
									insert_to_cursor(u8(text) .. ' ', MODULE.SmiEdit.input_edit_text)
									imgui.CloseCurrentPopup()
								end
							end
							imgui.Separator()
							if imgui.Button(fa.CIRCLE_XMARK .. u8(" Закрыть"), imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.EndPopup()
						end
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.SHOP .. u8" Бизнесы " .. fa.SHOP, nil, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoMove) then
							local business = {
								'АЗС', 'Водная АЗС', 'Бар', 'Отель', 'Закусочная', 'Ларек с уличной едой', 'Магазин 24 на 7', 'Амуниция', 'Автомастерская', 'СТО', 
								'Магазин тюнинга', 'Аренда транспорта', 'Магазин аксессуаров', 'Магазин одежды', 'Ферма', 'Авторынок', 'Автомойка', 'Салон трейлеров',
								'Телефонная компания', 'Рекламные баннеры', 'Телефонные будки', 'Школа танцев', 'Спортзал', 'Магазин рыбалки', 'Ломбард', 'Шахта', 
								'Наземная нефтевышка', 'Водная нефтевышка', 'Эликсир Мастер', 'Секонд-хенд', 'Мастерская одежды', 'Магазин видеокарт'
							}
							imgui.PushItemWidth(200 * settings.ui.dpi)
							imgui.InputTextWithHint(u8(''), u8('Ищите нужный вам бизнес...'), MODULE.SmiEdit.input_search, 64)
							imgui.Separator()
							local input_decoded = u8:decode(ffi.string(MODULE.SmiEdit.input_search)):rlower()
							if imgui.BeginChild("bizlist", imgui.ImVec2(200 * settings.ui.dpi, 150 * settings.ui.dpi), true) then
								for id, name in pairs(business) do
									if input_decoded == "" or name:rlower():find(input_decoded, 1, true) then
										if imgui.Selectable(u8(name)) then
											insert_to_cursor('"' .. u8(name) .. '" ', MODULE.SmiEdit.input_edit_text)
											imgui.CloseCurrentPopup()
										end
									end
								end
							end
							imgui.EndChild()
							imgui.Separator()
							if imgui.Button(fa.CIRCLE_XMARK .. u8(" Закрыть"), imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.EndPopup()
						end
						imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
						if imgui.BeginPopupModal(fa.MAP_LOCATION_DOT .. u8" Локации " .. fa.MAP_LOCATION_DOT, nil, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoMove) then
							local locations = {
								'г. Лос-Сантос.', 'г. Сан-Фиерро.', 'г. Лас-Вентурас.', 'г. Арзамас.', 'г. Эдово.', 
								'любой точке штата.', 'любой точке округа.', 'опасном районе.',
								'д. Паломино Крик.', 'д. Ред Каунтри.', 'д. Монтгомери.', 'д. Лас Баранкас.', 'д. Ангел Пейн.', 
								'д. Эль Кебрадос.', 'д. Лас Пайсадас.', 'д. Тьерра Робада.', 'д. БлуБерри.', 'п. Батырево.',
								'Полиция ЛС', 'Полиция ЛВ', 'Полиция СФ', 'Полиция ВС', 'Областная полиция', 'Полиция Южного', 'Городская полиция',
								'ФБР', 'ФСБ', "КТЦ", 'Армия ЛС', 'Армия СФ', 'Армия', 'Тюрьма строгого режима',
								'TV студия', 'TV студия ЛС', 'TV студия ЛВ', 'TV студия СФ', 'TV студия ВС', 'Новостное агентство',
								'Больница ЛС', 'Больница ЛВ', 'Больница СФ', 'Больница ВС', 'Больница Джефферсон', 'Больница Южного', 'Городская больница',
								'Правительство', 'Суд', 'Центр лицензирования', 'Пожарный департамент', 'Страховая компания',
								'Russian Mafia', 'Yakuza', 'La Cosa Nostra', 'Warlock MC', 'Tierra Robada Bikers', 'Столичная Мафия', 'Северная Мафия', 'Южная Мафия',
								'Grove Street', 'Los Santos Vagos', 'East Side Ballas', 'Varrios Los Aztecas', 'The Rifa', 'Night Wolves'
							}
							imgui.PushItemWidth(200 * settings.ui.dpi)
							imgui.InputTextWithHint(u8(''), u8('Ищите нужную вам локацию...'), MODULE.SmiEdit.input_search, 64)
							imgui.Separator()
							local input_decoded = u8:decode(ffi.string(MODULE.SmiEdit.input_search)):rlower()
							if imgui.BeginChild("locateslist", imgui.ImVec2(200 * settings.ui.dpi, 150 * settings.ui.dpi), true) then
								for id, name in pairs(locations) do
									if input_decoded == "" or name:rlower():find(input_decoded, 1, true) then
										if imgui.Selectable(u8(name)) then
											insert_to_cursor(u8(name) .. ' ', MODULE.SmiEdit.input_edit_text)
											imgui.CloseCurrentPopup()
										end
									end
								end
							end
							imgui.EndChild()
							imgui.Separator()
							if imgui.Button(fa.CIRCLE_XMARK .. u8(" Закрыть"), imgui.ImVec2(imgui.GetMiddleButtonX(1), 25 * settings.ui.dpi)) then
								imgui.CloseCurrentPopup()
							end
							imgui.EndPopup()
						end
						for i, label in ipairs(group.items) do
							local btns = (label == 'с гравировкой +') and 1 or group.per_row
							if imgui.Button(u8(label), imgui.ImVec2(imgui.GetMiddleButtonX(btns), 25 * settings.ui.dpi)) then
								if label == "Жильё" then
									imgui.OpenPopup(fa.HOUSE .. u8" Жильё " .. fa.HOUSE)
								elseif label == "Марки" then
									imgui.OpenPopup(fa.CAR .. u8" Марки транспорта " .. fa.CAR)
								elseif label == "Локации" then
									imgui.OpenPopup(fa.MAP_LOCATION_DOT .. u8" Локации " .. fa.MAP_LOCATION_DOT)
								elseif label == "Бизнесы" then
									imgui.OpenPopup(fa.SHOP .. u8" Бизнесы " .. fa.SHOP)
								elseif label == "Наборы" then
									imgui.OpenPopup(fa.BUILDING .. u8" Наборы в организации/семьи " .. fa.BUILDING)
								else
									local text_to_insert = ''
									if group.id:find('1') or group.id:find('2') or (group.id:find('4') and label ~= 'Договорная' and label ~= 'Свободный') then
										text_to_insert = label .. ' '
									else
										text_to_insert = label
									end
									insert_to_cursor(u8(text_to_insert), MODULE.SmiEdit.input_edit_text)
								end
							end
							if group.per_row > 1 and (i % group.per_row ~= 0) then imgui.SameLine() end
						end
					end
					imgui.EndChild()
					if gi < #smi_groups then imgui.SameLine() end
				end
				imgui.Separator()
			end
			local send_ad_label = IS_MOBILE and " Опубликовать" or " Опубликовать [Enter]"
			if imgui.Button(fa.CIRCLE_ARROW_RIGHT .. u8(send_ad_label), imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
				send_editor_ad()
			end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_XMARK .. u8' Отклонить', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
				if u8:decode(ffi.string(MODULE.SmiEdit.input_edit_text)) == '' then
					reason_cancel = 'Отказ ПРО'
				else
					reason_cancel = u8:decode(ffi.string(MODULE.SmiEdit.input_edit_text))
				end
				sampSendDialogResponse(MODULE.SmiEdit.ad_dialog_id, 0, 0, reason_cancel)
				set_cursor_input_text(MODULE.SmiEdit.input_edit_text, '')
				MODULE.SmiEdit.Window[0] = false
				MODULE.SmiEdit.is_active_ad = false
			end
			imgui.SameLine()
			if imgui.Button(fa.FORWARD .. u8' Пропустить', imgui.ImVec2(imgui.GetMiddleButtonX(3), 25 * settings.ui.dpi)) then
				MODULE.SmiEdit.skip_dialog = true
				sampSendChat('/mm')
				set_cursor_input_text(MODULE.SmiEdit.input_edit_text, '')
				MODULE.SmiEdit.is_active_ad = false
				MODULE.SmiEdit.Window[0] = false
			end
			imgui.End()
		end
	)
end
if isMode('gov') then
	imgui.OnFrame(
		function() return MODULE.Zeks.Window[0] end,
		function(player)
			imgui.SetNextWindowPos(imgui.ImVec2(settings.windows_pos.zeks_menu.x, settings.windows_pos.zeks_menu.y), imgui.Cond.FirstUseEver)
			imgui.SetNextWindowSizeConstraints(imgui.ImVec2(0, 0), imgui.ImVec2(sizeX, sizeY * 0.75))
			imgui.Begin(fa.HANDCUFFS .. u8" Список заключенных игроков (всего " .. #MODULE.Zeks.all .. u8') ' .. fa.HANDCUFFS, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize)
			change_dpi()
			if tonumber(#MODULE.Zeks.all) == 0 then 
				msg('Сейчас на сервере нет заключенных игроков!')
				MODULE.Zeks.Window[0] = false
			end
			safery_disable_cursor(player)
			if not IS_LAUNCHER_EDITION and settings.gov.auto_update_zeks then
				local text_time_wait = tostring(15 - tonumber(MODULE.Zeks.updzeks.time))
				if tonumber(text_time_wait) < 10 then text_time_wait = '0' .. text_time_wait end
				imgui.Text(u8('Автоматическое обновление списка заключенных будет через ') .. tostring(text_time_wait) .. u8(' секунд'))
				imgui.Separator()
			else
				if imgui.Button(u8'Обновить список заключенных', imgui.ImVec2(450 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					MODULE.Zeks.Window[0] = false
					if not IS_LAUNCHER_EDITION then msg('Вы можете включить автообновление списка /zeks в /helper - Ассистент') end
					sampProcessChatInput('/zeks')
				end
				imgui.Separator()
			end	
			imgui.Columns(4)
			imgui.CenterColumnText(u8("Никнейм"))
			imgui.SetColumnWidth(-1, 200 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(u8("Время"))
			imgui.SetColumnWidth(-1, 65 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(u8("Нахождение"))
			imgui.SetColumnWidth(-1, 100 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(u8("Адвокат"))
			imgui.SetColumnWidth(-1, 100 * settings.ui.dpi)
			imgui.Columns(1)
			imgui.ClippedList(MODULE.Zeks.all, function(v, i)
				imgui.Separator()
				imgui.Columns(4)
				if sampGetPlayerColor(v.id) == 368966908 then
					imgui_RGBA = (settings.ui.theme ~= 2) and imgui.ImVec4(1, 1, 1, 1) or imgui.ImVec4(0, 0, 0, 1)
					imgui.CenterColumnColorText(imgui_RGBA, u8(v.nick) .. ' [' .. v.id .. ']')
				else
					local rgbNormalized = argbToRgbNormalized(sampGetPlayerColor(v.id))
					local imgui_RGBA = imgui.ImVec4(rgbNormalized[1], rgbNormalized[2], rgbNormalized[3], 1)
					imgui.CenterColumnColorText(imgui_RGBA, u8(v.nick) .. ' [' .. v.id .. ']')
				end
				imgui.NextColumn()
				imgui.CenterColumnText(u8(v.time .. ' мин.'))
				imgui.NextColumn()
				imgui.CenterColumnText(u8(v.kpz))
				imgui.NextColumn()
				imgui.CenterColumnText(u8(v.adv))
				imgui.Columns(1)
			end)
			
			local posX, posY = imgui.GetWindowPos().x, imgui.GetWindowPos().y
			if posX ~= settings.windows_pos.zeks_menu.x or posY ~= settings.windows_pos.zeks_menu.y then
				settings.windows_pos.zeks_menu = {x = posX, y = posY}
				save_settings()
			end
			imgui.End()
		end
	)
end
------------------------------------------ FAST MENU GUI -------------------------------------------
imgui.OnFrame(
    function() return MODULE.FastMenu.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		imgui.Begin(fa.USER .. ' '.. u8(sampGetPlayerNickname(MODULE.FastMenu.player_id)) ..' [' .. MODULE.FastMenu.player_id .. ']##FastMenu', MODULE.FastMenu.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.AlwaysAutoResize)
		change_dpi()
		local check = false
		for index, command in ipairs(get_fastmenu_commands()) do
			if command.enable and command.in_fastmenu and MODULE.CommandNames[command.cmd:lower()] == command then
				if imgui.Button(u8(command.description) .. '##hm_' .. index, imgui.ImVec2(290 * settings.ui.dpi, 30 * settings.ui.dpi)) then
					sampProcessChatInput("/" .. command.cmd .. " " .. MODULE.FastMenu.player_id)
					MODULE.FastMenu.Window[0] = false
				end
				check = true
			end
		end
		if not check then
			msg('Настройте FastMenu в /helper - Меню - FastMenu')
			MODULE.FastMenu.Window[0] = false
		end
		imgui.End()
    end
)
imgui.OnFrame(
    function() return MODULE.FastMenuButton.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(settings.windows_pos.mobile_fastmenu_button.x, settings.windows_pos.mobile_fastmenu_button.y), imgui.Cond.FirstUseEver)
		imgui.Begin(fa.BUILDING_SHIELD .." Arizona Helper##fast_menu_button", MODULE.FastMenuButton.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoBackground + imgui.WindowFlags.NoScrollbar)
		change_dpi()
		if imgui.Button(fa.IMAGE_PORTRAIT .. u8' Взаимодействие ') then
			local players = get_players()
			if #players == 1 then
				show_fast_menu(players[1])
				MODULE.FastMenuButton.Window[0] = false
			elseif #players > 1 then
				MODULE.FastMenuPlayers.Window[0] = true
				MODULE.FastMenuButton.Window[0] = false
			end
		end
		local posX, posY = imgui.GetWindowPos().x, imgui.GetWindowPos().y
		if posX ~= settings.windows_pos.mobile_fastmenu_button.x or posY ~= settings.windows_pos.mobile_fastmenu_button.y then
			settings.windows_pos.mobile_fastmenu_button = {x = posX, y = posY}
			save_settings()
		end
		imgui.End()
    end
)
imgui.OnFrame(
    function() return MODULE.FastMenuPlayers.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		imgui.Begin(getHelperIcon() .. u8" Выберите игрока " .. getHelperIcon() .. "##fast_menu_players", MODULE.FastMenuPlayers.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
		change_dpi()
		local players = get_players()
		if #players == 0 then
			show_fast_menu(players[1])
			MODULE.FastMenuPlayers.Window[0] = false
		elseif #players >= 1 then
			for _, player in ipairs(players) do
				local id = tonumber(player)
				if imgui.Button(u8(sampGetPlayerNickname(id)), imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
					if #players ~= 0 then show_fast_menu(id) end
					MODULE.FastMenuPlayers.Window[0] = false
				end
			end
		end
		imgui.End()
    end
)
imgui.OnFrame(
    function() return MODULE.LeaderFastMenu.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		imgui.Begin(getUserIcon() .. ' ' .. u8(sampGetPlayerNickname(MODULE.LeaderFastMenu.player_id)) .. ' [' .. MODULE.LeaderFastMenu.player_id .. ']##LeaderFastMenu', MODULE.LeaderFastMenu.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoMove + imgui.WindowFlags.AlwaysAutoResize)
		change_dpi()
		local check = false
		for _, command in ipairs(modules.commands.data.fraction_manage.my) do
			if command.enable and command.arg == '{id}' and command.in_fastmenu then
				if imgui.Button(u8(command.description), imgui.ImVec2(290 * settings.ui.dpi, 30 * settings.ui.dpi)) then
					sampProcessChatInput("/" .. command.cmd .. " " .. MODULE.LeaderFastMenu.player_id)
					MODULE.LeaderFastMenu.Window[0] = false
				end
				check = true
			end
		end
		if IS_MOBILE and not check then
			msg('Настройте Leader FastMenu в /helper - Меню - Leader FastMenu')
			MODULE.LeaderFastMenu.Window[0] = false
		elseif not IS_MOBILE then
			if imgui.Button(u8"Выдать выговор",imgui.ImVec2(290 * settings.ui.dpi, 30 * settings.ui.dpi)) then
				sampSetChatInputEnabled(true)
				sampSetChatInputText('/vig ' .. MODULE.LeaderFastMenu.player_id .. ' ')
				MODULE.LeaderFastMenu.Window[0] = false
			end
			if imgui.Button(u8"Уволить из организации",imgui.ImVec2(290 * settings.ui.dpi, 30 * settings.ui.dpi)) then
				sampSetChatInputEnabled(true)
				sampSetChatInputText('/unv ' .. MODULE.LeaderFastMenu.player_id .. ' ')
				MODULE.LeaderFastMenu.Window[0] = false
			end
		end
		imgui.End()
    end
)
------------------------------------------- PIEMENU GUI --------------------------------------------
function iconTextFormat(item)
    if item.icon and item.icon ~= '' and fa[item.icon] then return fa[item.icon] .. ' ' .. u8(item.name) end
    return u8(item.name)
end
function drawPieSub(v)
    if pie.BeginPieMenu(iconTextFormat(v)) then
        for _, item in ipairs(v.next) do
            if item.next == nil then
                if pie.PieMenuItem(iconTextFormat(item)) then sampProcessChatInput(item.action) end
            elseif type(item.next) == 'table' then
                drawPieSub(item)
            end
        end
        pie.EndPieMenu()
    end
end

imgui.OnFrame(
	function() return MODULE.PieMenu.Window[0] end,
	function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(settings.windows_pos.pie.x, settings.windows_pos.pie.y), imgui.Cond.FirstUseEver)
		imgui.Begin('##MODULE.PieMenu.Window', MODULE.PieMenu.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoBackground + imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoScrollbar)
		safery_disable_cursor(player)
		if IS_MOBILE then
			imgui.Button(fa.GEAR .. '##PieMenuButton', imgui.ImVec2(50 * settings.ui.dpi, 50 * settings.ui.dpi))
			if imgui.IsItemClicked(0) then imgui.OpenPopup("PieMenu") end
		else
			if isKeyJustPressed(VK_MBUTTON) then
				imgui.OpenPopup('PieMenu')
			elseif imgui.IsMouseClicked(2) then

			end
		end
		if pie.BeginPiePopup('PieMenu', 2) then
			if not IS_MOBILE then player.HideCursor = false end
			if #modules.piemenu.data == 0 then msg('Настройте PieMenu в /helper - Меню - PieMenu') end
			for _, item in ipairs(modules.piemenu.data) do
				if item.next == nil then
					if pie.PieMenuItem(iconTextFormat(item)) then sampProcessChatInput(item.action) end
				else
					drawPieSub(item)
				end
			end
			pie.EndPiePopup()
		end
		local posX, posY = imgui.GetWindowPos().x, imgui.GetWindowPos().y
		if posX ~= settings.windows_pos.pie.x or posY ~= settings.windows_pos.pie.y then
			settings.windows_pos.pie = {x = posX, y = posY}
			save_settings()
		end
		imgui.End()
	end
)
function getScoreboardPlayerIds(input, my_id, online)
	local cache = MODULE.Scoreboard.players_cache
	local now = imgui.GetTime()
	if cache.input == input and cache.my_id == my_id and cache.online == online and now - cache.updated_at < 1 then return cache.ids end

	local ids = {}
	if input == '' then ids[1] = my_id end
	for id = 0, sampGetMaxPlayerId() do
		if (id == my_id or sampIsPlayerConnected(id)) and (input ~= '' or id ~= my_id) then
			if input == '' or tostring(id):find(input, 1, true) or (sampGetPlayerNickname(id) or ''):rlower():find(input, 1, true) then
				ids[#ids + 1] = id
			end
		end
	end
	cache.ids = ids
	cache.input = input
	cache.my_id = my_id
	cache.online = online
	cache.updated_at = now
	return ids
end
------------------------------------------ SCOREBOARD GUI ------------------------------------------
imgui.OnFrame(
    function() return MODULE.Scoreboard.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		imgui.SetNextWindowSize(imgui.ImVec2(600 * settings.ui.dpi, 440	* settings.ui.dpi), imgui.Cond.Always)
		imgui.Begin("##Begin", MODULE.Scoreboard.Window , imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoScrollbar)
		change_dpi()
		local online = sampGetPlayerCount(false)
		local maxOnline = (tonumber(getServerNumber()) == 200) and 749 or 999
		if online >= maxOnline then
			imgui.Button(online .. '(+' .. MODULE.Scoreboard.queue .. ') Online')
			getServerQueue()
		else
			imgui.Button(online .. ' Online')
		end
		imgui.SameLine()
		imgui.CenterButton(' ' .. u8(sampGetCurrentServerName()) .. ' ')
		imgui.SameLine()
		imgui.SetCursorPosX(imgui.GetWindowWidth() - 146 * settings.ui.dpi)
		imgui.PushItemWidth(114 * settings.ui.dpi)
		imgui.InputTextWithHint(u8'', u8'Поиск ID/Nickname', MODULE.Scoreboard.inputField, 256)
		imgui.SameLine()
		imgui.SetCursorPosX( imgui.GetWindowWidth() - 30 * settings.ui.dpi)
		if imgui.Button(fa.CIRCLE_XMARK) then MODULE.Scoreboard.Window[0] = false end
		imgui.Separator()
		if imgui.BeginChild('##binder_edit', imgui.ImVec2(592 * settings.ui.dpi, 396 * settings.ui.dpi), false) then
			imgui.Columns(5)
			imgui.SetColumnWidth(-1, 45 * settings.ui.dpi) imgui.CenterColumnText('ID') imgui.NextColumn()
			imgui.SetColumnWidth(-1, 370 * settings.ui.dpi) imgui.CenterColumnText('Nickname') imgui.NextColumn()
			imgui.SetColumnWidth(-1, 55 * settings.ui.dpi) imgui.CenterColumnText('Score') imgui.NextColumn()
			imgui.SetColumnWidth(-1, 55 * settings.ui.dpi) imgui.CenterColumnText('Ping') imgui.NextColumn()
			imgui.SetColumnWidth(-1, 60 * settings.ui.dpi) imgui.CenterColumnText('Action') imgui.NextColumn()
			local input_decoded = u8:decode(ffi.string(MODULE.Scoreboard.inputField)):rlower()
			local my_id = MODULE.Binder.tag.my_id()
			local player_ids = getScoreboardPlayerIds(input_decoded, my_id, online)
			local clipper = imgui.ImGuiListClipper()
			clipper:Begin(#player_ids)
			while clipper:Step() do
				for i = clipper.DisplayStart + 1, clipper.DisplayEnd do
					local id = player_ids[i]
					imgui.Separator()
					if id == my_id or sampIsPlayerConnected(id) then
						drawScoreboardPlayer(id)
					else
						local row_height = imgui.GetTextLineHeight()
						row_height = math.max(row_height, 22 * settings.ui.dpi)
						for column = 1, 5 do
							imgui.Dummy(imgui.ImVec2(0, row_height))
							imgui.NextColumn()
						end
						MODULE.Scoreboard.players_cache.updated_at = -math.huge
					end
				end
			end
			clipper:End()
			imgui.NextColumn()
			imgui.Columns(1)
			imgui.Separator()
		end
		imgui.EndChild()
		imgui.End()
    end
)
local mobileColors = {
	[4261215253] = 368966908,
	[4294967168] = 368966908,
	[4294967040] = 368966908,
	[1717460481] = 23486046,
	[4286480000] = 2164227710,
	[2570282624] = 2157523814,
	[2573611904] = 2157536819,
	[4284887936] = 2164221491,
	[9643929] = 2566951719,
	[3484370560] = 2161094470,
	[4286578816] = 2164228096,
	[139422719] = 2150852249,
	[2516714112] = 2157314562,
	[5177216] = 2147503871,
	[4849536] = 2147503871,
	[3126074752] = 2159694877,
	[3439263872] = 2160918272,
	[3183328640] = 2159918525,
	[3422604441] = 2580283596,
	[1718026137] = 2573625087,
	[4294967295] = 2580667164,
	[3520797849] = 2580667164,
	[2826467456] = 2158524536,
	[16769689] = 2566979554
}
function drawScoreboardPlayer(id)
	local nickname = u8(sampGetPlayerNickname(id))
	local score = sampGetPlayerScore(id)
	local ping = sampGetPlayerPing(id)
	local color = sampGetPlayerColor(id)
	if IS_MOBILE then if mobileColors[color] then color = mobileColors[color] end end
	local rgbNormalized = argbToRgbNormalized(color)
	local imgui_RGBA = imgui.ImVec4(rgbNormalized[1], rgbNormalized[2], rgbNormalized[3], 1)
	imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(tostring(id)).x / 2)
	if score == 0 then imgui.Text(tostring(id)) else imgui.TextColored(imgui_RGBA, tostring(id)) end
	imgui.NextColumn()
	if score == 0 then
		imgui.Text(" "..tostring(nickname)) imgui.SameLine() imgui.Text(u8"[Авторизация]")
	else
		imgui.TextColored(imgui_RGBA, ' ' .. nickname)
	end
	imgui.NextColumn()	
	imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(tostring(score)).x / 2)
	if score == 0 then imgui.Text(tostring(score)) else imgui.TextColored(imgui_RGBA, tostring(score)) end
	imgui.NextColumn()
	if score == 0 then
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(tostring(0)).x / 2)
		imgui.Text("0")
	else
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(tostring(ping)).x / 2)
		imgui.TextColored(imgui_RGBA, tostring(ping))
	end
	imgui.NextColumn()
	if imgui.Button(fa.COPY .. "##" .. id, imgui.ImVec2(21 * settings.ui.dpi, 22 * settings.ui.dpi)) then setClipboardText(tostring(nickname)) end
	imgui.SameLine()
	if imgui.Button(fa.PHONE .. "##" .. id, imgui.ImVec2(21 * settings.ui.dpi, 22 * settings.ui.dpi)) then
		MODULE.Scoreboard.call_checker = true
		sampSendChat("/number " .. id)
	end
	imgui.NextColumn()
end
-------------------------------------------- UPDATE GUI --------------------------------------------
imgui.OnFrame(
    function() return MODULE.Update.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		imgui.Begin(fa.CIRCLE_INFO .. u8" Доступно обновление Arizona Helper ".. fa.CIRCLE_INFO .. "##update_window", _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize )
		if not IS_MOBILE then change_dpi() end
		imgui.CenterText(u8("Список изменений в новой версии:"))
		for line in MODULE.Update.info:gmatch("[^\r\n]+") do imgui.BulletText(u8(line)) end
		imgui.Separator()
		if not MODULE.Update.version:find('VIP') then
			if imgui.Button(fa.CLOCK .. u8' Напомнить позже', imgui.ImVec2(250 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				isUpdateChecked = true
				MODULE.Update.Window[0] = false
			end
			imgui.SameLine()
			if imgui.Button(fa.DOWNLOAD ..u8' Обновить до ' .. u8(MODULE.Update.version), imgui.ImVec2(250 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				download_file = 'helper'
				downloadFileFromUrlToPath(MODULE.Update.url, worked_dir .. "/Arizona Helper.lua")
				MODULE.Update.Window[0] = false
			end
		else
			if imgui.Button(fa.DOWNLOAD ..u8' Обновить до ' .. u8(MODULE.Update.version) .. u8' через кабинет ' .. fa.DOWNLOAD, imgui.ImVec2(500 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				openLink('https://mtgmods.com/dashboard')
				reload_script = true
				thisScript():unload()
			end
		end
		imgui.End()
    end
)
------------------------------------------- CAMHACK GUI --------------------------------------------
imgui.OnFrame(
    function() return settings.general.camhack and MODULE.CamHack.active and MODULE.CamHack.ControlWindow[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
		imgui.Begin(fa.CAMERA..u8" Свободная камера##camhack", MODULE.CamHack.ControlWindow, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoScrollbar)
		change_dpi()
		if imgui.BeginChild('##1', imgui.ImVec2(150 * settings.ui.dpi, 120 * settings.ui.dpi), true) then
			imgui.CenterText('Main Camera')
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_LEFT .. fa.CIRCLE_UP .. '##1',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_left_foward() end
			if imgui.IsItemActive() then camhack_left_foward() end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_UP,imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_foward() end
			if imgui.IsItemActive() then camhack_foward() end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_RIGHT .. fa.CIRCLE_UP .. '##2',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_right_foward() end
			if imgui.IsItemActive() then camhack_right_foward() end
			if imgui.Button(fa.CIRCLE_LEFT,imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_left() end
			if imgui.IsItemActive() then camhack_left() end
			imgui.SameLine()
			if imgui.Button(fa.USER .. '##drone_return',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_on() end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_RIGHT,imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_right() end
			if imgui.IsItemActive() then camhack_right() end
			if imgui.Button(fa.CIRCLE_LEFT .. fa.CIRCLE_DOWN .. '##4',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_left_back() end
			if imgui.IsItemActive() then camhack_left_back() end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_DOWN,imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_back() end
			if imgui.IsItemActive() then camhack_back() end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_RIGHT .. fa.CIRCLE_DOWN .. '##5',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_right_back() end
			if imgui.IsItemActive() then camhack_right_back() end
		end
		imgui.EndChild()
		imgui.SameLine()
		if imgui.BeginChild('##2', imgui.ImVec2(150 * settings.ui.dpi, 120 * settings.ui.dpi), true) then
			imgui.CenterText('Height & Angle')
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_LEFT .. fa.CIRCLE_UP .. '##11',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then
				camhack_angle_left()
				camhack_up()
			end
			if imgui.IsItemActive() then
				camhack_angle_left()
				camhack_up()
			end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_UP .. '##22',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_up() end
			if imgui.IsItemActive() then camhack_up() end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_RIGHT .. fa.CIRCLE_UP .. '##22',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then
				camhack_angle_right()
				camhack_up()
			end
			if imgui.IsItemActive() then
				camhack_angle_right()
				camhack_up()
			end
			if imgui.Button(fa.CIRCLE_LEFT .. '##22',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_angle_left() end
			if imgui.IsItemActive() then camhack_angle_left() end
			imgui.SameLine()
			if imgui.Button('##33',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then

			end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_RIGHT .. '##22',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_angle_right() end
			if imgui.IsItemActive() then camhack_angle_right() end
			if imgui.Button(fa.CIRCLE_LEFT .. fa.CIRCLE_DOWN .. '##44',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then
				camhack_angle_left()
				camhack_down()
			end
			if imgui.IsItemActive() then
				camhack_angle_left()
				camhack_down()
			end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_DOWN .. '##22',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then camhack_down() end
			if imgui.IsItemActive() then camhack_down() end
			imgui.SameLine()
			if imgui.Button(fa.CIRCLE_RIGHT .. fa.CIRCLE_DOWN .. '##55',imgui.ImVec2(imgui.GetMiddleButtonX(3), 0)) then
				camhack_angle_right()
				camhack_down()
			end
			if imgui.IsItemActive() then
				camhack_angle_right()
				camhack_down()
			end
		end
		imgui.EndChild()
		imgui.SameLine()
		if imgui.BeginChild('##3', imgui.ImVec2(55 * settings.ui.dpi, 120 * settings.ui.dpi), true) then
			imgui.CenterText('Speed')
			imgui.Separator()
			if imgui.Button(fa.CIRCLE_PLUS, imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then camhack_speed_plus() end
			if imgui.IsItemActive() then camhack_speed_plus() end
			if imgui.Button(MODULE.CamHack.speed .. '##88', imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then

			end
			if imgui.Button(fa.CIRCLE_MINUS, imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then camhack_speed_minus() end
			if imgui.IsItemActive() then camhack_speed_minus() end
		end
		imgui.EndChild()
		imgui.SameLine()
		if imgui.BeginChild('##4', imgui.ImVec2(55 * settings.ui.dpi, 120 * settings.ui.dpi), true) then
			imgui.CenterText('Other')
			imgui.Separator()
			if imgui.Button(fa.LAYER_GROUP, imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then
				modules.camhack.data.general.hud = not modules.camhack.data.general.hud
				save_module('camhack')
			end
			if imgui.Button('##88', imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then

			end
			if imgui.Button(fa.POWER_OFF,imgui.ImVec2(imgui.GetMiddleButtonX(1), 0)) then
				camhack_off()
				MODULE.CamHack.ControlWindow[0] = false
			end
		end
		imgui.EndChild()
		imgui.End()
		if not MODULE.CamHack.ControlWindow[0] and MODULE.CamHack.active then camhack_off() end
    end
)
-------------------------------------------- OTHER GUI ---------------------------------------------
imgui.OnFrame(
    function() return MODULE.RPWeapon.Window[0] end,
    function(player)
        imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(600 * settings.ui.dpi, 425 * settings.ui.dpi), imgui.Cond.FirstUseEver)
        imgui.Begin(fa.GUN .. u8" RP-отыгровка оружия в чате " .. fa.GUN, MODULE.RPWeapon.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize)
		change_dpi()
        imgui.PushItemWidth(385 * settings.ui.dpi)
        imgui.InputTextWithHint(u8'##inputsearch_weapon_name', u8('Введите ID или название оружия для поиска...'), MODULE.RPWeapon.input_search, 256)
		imgui.SameLine()
		if imgui.Button(u8("Включить всё")) then
			for index, value in ipairs(modules.weapon.data.list) do value.enable = true end
			initialize_weapon()
			save_module('weapon')
		end		
		imgui.SameLine()
		if imgui.Button(u8("Отключить всё")) then
			for index, value in ipairs(modules.weapon.data.list) do value.enable = false end
			save_module('weapon')
		end		
		if imgui.BeginChild('##rpweapon', imgui.ImVec2(588 * settings.ui.dpi, 361 * settings.ui.dpi), true) then
			imgui.Columns(3)
			imgui.CenterColumnText(u8"Работоспособность")
			imgui.SetColumnWidth(-1, 150 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(u8"ID и название оружия")
			imgui.SetColumnWidth(-1, 300 * settings.ui.dpi)
			imgui.NextColumn()
			imgui.CenterColumnText(u8"Расположение")
			imgui.SetColumnWidth(-1, 150 * settings.ui.dpi)
			imgui.Columns(1)
			imgui.Separator()
			local decoded_input = u8:decode(ffi.string(MODULE.RPWeapon.input_search))
			local weapons = getGuiListData(modules.weapon, modules.weapon.data.list, decoded_input, function()
				local rows = {}
				for index, value in ipairs(modules.weapon.data.list) do
					if decoded_input == '' or (value.name and value.name:rupper():find(decoded_input:rupper(), 1, true)) or value.id == tonumber(decoded_input) then
						rows[#rows + 1] = {index = index, weapon = value}
					end
				end
				return rows
			end)
			imgui.ClippedList(weapons, function(row)
				local index, value = row.index, row.weapon
				imgui.Columns(3)
				if value.enable then
					if imgui.CenterColumnSmallButton(fa.SQUARE_CHECK .. u8'  (работает)##' .. index, imgui.ImVec2(imgui.GetMiddleButtonX(5), 0)) then
						value.enable = not value.enable
						save_module('weapon')
					end
				else
					if imgui.CenterColumnSmallButton(fa.SQUARE .. u8' (отключён)##' .. index, imgui.ImVec2(imgui.GetMiddleButtonX(5), 0)) then
						value.enable = not value.enable
						save_module('weapon')
					end
				end
				imgui.NextColumn()
				imgui.CenterColumnText('[' .. value.id .. '] ' .. u8(value.name))
				imgui.SameLine()
				if imgui.SmallButton(fa.PEN_TO_SQUARE .. '##weapon_name' .. index) then
					_G.weapon_input = imgui.new.char[256]()
					imgui.StrCopy(_G.weapon_input, u8(value.name))
					MODULE.RPWeapon.edit_item = value
					MODULE.RPWeapon.edit_index = index
					imgui.OpenPopup(fa.GUN .. u8' Название оружия ' .. fa.GUN .. '##weapon_name' .. index)
				end
				imgui.NextColumn()
				local position = ''
				if value.rpTake == 1 then
					position = 'Спина'
				elseif value.rpTake == 2 then
					position = 'Карман'
				elseif value.rpTake == 3 then
					position = 'Пояс'
				elseif value.rpTake == 4 then
					position = 'Кобура'
				end
				imgui.CenterColumnText(u8(position))
				imgui.SameLine()
				if imgui.SmallButton(fa.PEN_TO_SQUARE .. '##weapon_position' .. index) then
					MODULE.RPWeapon.ComboTags[0] = value.rpTake - 1
					MODULE.RPWeapon.edit_item = value
					MODULE.RPWeapon.edit_index = index
					imgui.OpenPopup(fa.GUN .. u8' Расположение оружия##weapon_name' .. index)
				end
				imgui.Columns(1)
				imgui.Separator()
			end)
			if MODULE.RPWeapon.edit_item then
				local index, value = MODULE.RPWeapon.edit_index, MODULE.RPWeapon.edit_item
				imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
				if imgui.BeginPopupModal(fa.GUN .. u8' Название оружия ' .. fa.GUN .. '##weapon_name' .. index, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoScrollbar) then
					change_dpi()
					imgui.PushItemWidth(400 * settings.ui.dpi)
					imgui.InputText(u8'##weapon_name', _G.weapon_input, 256)
					if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
						imgui.CloseCurrentPopup()
					end
					imgui.SameLine()
					if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
						value.name = u8:decode(ffi.string(_G.weapon_input))
						save_module('weapon')
						initialize_weapon()
						_G.weapon_input = nil
						imgui.CloseCurrentPopup()
					end
					imgui.EndPopup()
				end
				imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
				if imgui.BeginPopupModal(fa.GUN .. u8' Расположение оружия##weapon_name' .. index, _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoScrollbar) then
					change_dpi()
					imgui.PushItemWidth(400 * settings.ui.dpi)
					imgui.Combo(u8'##' .. index, MODULE.RPWeapon.ComboTags, MODULE.RPWeapon.ImItems, 4)
					if imgui.Button(fa.CIRCLE_XMARK .. u8' Отмена', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
						imgui.CloseCurrentPopup()
					end
					imgui.SameLine()
					if imgui.Button(fa.FLOPPY_DISK .. u8' Сохранить', imgui.ImVec2(200 * settings.ui.dpi, 25 * settings.ui.dpi)) then
						value.rpTake = MODULE.RPWeapon.ComboTags[0] + 1
						save_module('weapon')
						initialize_weapon()
						imgui.CloseCurrentPopup()
					end
					imgui.EndPopup()
				end
			end
		end
		imgui.EndChild()
        imgui.End()
    end
)
imgui.OnFrame(
    function() return MODULE.Crosshair.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
		imgui.SetNextWindowSize(imgui.ImVec2(340 * settings.ui.dpi, 125 * settings.ui.dpi), imgui.Cond.FirstUseEver)
		imgui.Begin(getHelperIcon() .. " Arizona Helper " .. getHelperIcon() .. '##crosshair_menu', MODULE.Crosshair.Window, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize )
		change_dpi()
		imgui.Text(u8' Цвет прицела по умолчанию (без наведения)')
		imgui.SameLine()
		if imgui.ColorEdit3('## STANDART_COLOR', MODULE.Crosshair.standart_color, imgui.ColorEditFlags.NoInputs) then
			modules.crosshair.data.standart_color = imguiToRgb(MODULE.Crosshair.standart_color)
			save_module('crosshair')
		end
		imgui.Text(u8' Цвет прицела при наведении на игрока / NPC')
		imgui.SameLine()
		if imgui.ColorEdit3('## ENEMY_COLOR', MODULE.Crosshair.enemy_color, imgui.ColorEditFlags.NoInputs) then
			modules.crosshair.data.enemy_color = imguiToRgb(MODULE.Crosshair.enemy_color)
			save_module('crosshair')
		end
		imgui.Separator()
		if imgui.Checkbox(u8' Использование дальности стрельбы оружия', MODULE.Crosshair.check_weapon_range) then
			modules.crosshair.data.check_weapon_range = MODULE.Crosshair.check_weapon_range[0]
			if not MODULE.Crosshair.check_weapon_range[0] then
				MODULE.Crosshair.show_weapon_range[0] = false
				MODULE.Crosshair.is_legendary_stripe[0] = false
				modules.crosshair.data.show_weapon_range = false
				modules.crosshair.data.is_legendary_stripe = false
			end
			save_module('crosshair')
		end
		if imgui.Checkbox(u8' Показывать дистанцию и дальность оружия', MODULE.Crosshair.show_weapon_range) then
			modules.crosshair.data.show_weapon_range = MODULE.Crosshair.show_weapon_range[0]
			save_module('crosshair')
		end
		if imgui.Checkbox(u8' Учитывать лег. нашивку (+8 к макс. дальности)', MODULE.Crosshair.is_legendary_stripe) then
			modules.crosshair.data.is_legendary_stripe = MODULE.Crosshair.is_legendary_stripe[0]
			save_module('crosshair')
		end
		imgui.End()
    end
)
imgui.OnFrame(
    function() return MODULE.CommandStop.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 4, sizeY - 50 * settings.ui.dpi), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		imgui.Begin(getHelperIcon() .. " Arizona Helper " .. getHelperIcon() .. "##MODULE.CommandStop.Window", _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar)
		change_dpi()
		if imgui.Button(fa.CIRCLE_STOP .. u8' Остановить отыгровку') then
			MODULE.Binder.state.isStop = true
			MODULE.CommandStop.Window[0] = false
		end
		imgui.End()
    end
)
imgui.OnFrame(
    function() return MODULE.CommandPause.Window[0] end,
    function(player)
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / (IS_MOBILE and 4 or 2), sizeY - 60 * settings.ui.dpi), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		imgui.Begin(getHelperIcon() .." Arizona Helper " .. getHelperIcon() .. "##MODULE.CommandPause.Window", _, imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar)
		change_dpi()
		if MODULE.Binder.state.isPause then
			safery_disable_cursor(player)
			local label = ' Продолжить' .. (hotkey_ok and settings.binds.action and ' [' .. getNameKeysFrom(settings.binds.action) .. ']' or '')
			if imgui.Button(fa.CIRCLE_ARROW_RIGHT .. u8(label), imgui.ImVec2(180 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				MODULE.Binder.state.isPause = false
				MODULE.CommandPause.Window[0] = false
			end
			if not IS_MOBILE then imgui.SameLine() end
			if imgui.Button(fa.CIRCLE_XMARK .. u8' Завершить ', imgui.ImVec2(180 * settings.ui.dpi, 25 * settings.ui.dpi)) then
				MODULE.Binder.state.isStop = true 
				MODULE.Binder.state.isPause = false
				MODULE.CommandPause.Window[0] = false
			end
		else
			MODULE.CommandPause.Window[0] = false
		end
		imgui.End()
    end
)
-------------------------------------------- GUI ITEMS --------------------------------------------
function getGuiListData(owner, source, filter, build)
	local cache = owner.gui_list_cache
	if not cache or cache.source ~= source or cache.filter ~= filter or cache.count ~= #source then
		cache = {source = source, filter = filter, count = #source, items = build()}
		owner.gui_list_cache = cache
	end
	return cache.items
end
function imgui.ClippedList(items, draw_row)
	local clipper = imgui.ImGuiListClipper()
	clipper:Begin(#items)
	while clipper:Step() do
		for i = clipper.DisplayStart + 1, clipper.DisplayEnd do draw_row(items[i], i) end
	end
	clipper:End()
end
function getIconGuiRows(filter)
	return getGuiListData(MODULE.Icons, MODULE.Icons.keys, filter, function()
		local rows = {}
		for _, key in ipairs(MODULE.Icons.keys) do
			if filter == '' or key:find(filter, 1, true) then rows[#rows + 1] = key end
		end
		return rows
	end)
end
function getAdHistoryGuiRows(input, unique)
	local filter = input:rupper()
	local rows = getGuiListData(modules.ads_history, modules.ads_history.data, filter, function()
		local all, distinct, shown = {}, {}, {}
		for id, ad in ipairs(modules.ads_history.data) do
			if ad and ad.text and ad.my_text and (filter == '' or ad.my_text:rupper():find(filter, 1, true)) then
				local row = {id = id, ad = ad}
				all[#all + 1] = row
				if not shown[ad.my_text] then
					distinct[#distinct + 1] = row
					shown[ad.my_text] = true
				end
			end
		end
		return {all = all, unique = distinct}
	end)
	return unique and rows.unique or rows.all
end
function imgui.CenterUnderlineText(text)
	local width = imgui.GetWindowWidth()
    local calc = imgui.CalcTextSize(text)
    imgui.SetCursorPosX(width / 2 - calc.x / 2)
    local dl = imgui.GetWindowDrawList()
    local p = imgui.GetCursorScreenPos()
    imgui.Text(text)
    local size = imgui.GetItemRectSize()
    local Y = p.y + size.y
    dl:AddLine(imgui.ImVec2(p.x, Y), imgui.ImVec2(p.x + size.x, Y), imgui.GetColorU32(imgui.Col.Text), 1)
end
function imgui.TextQuestion(text)
    imgui.SameLine()
    imgui.TextDisabled('(?)')
    if imgui.IsItemHovered() then
        imgui.BeginTooltip()
        imgui.Text(text)
        imgui.EndTooltip()
    end
end
function imgui.CenterText(text)
    local width = imgui.GetWindowWidth()
    local calc = imgui.CalcTextSize(text)
    imgui.SetCursorPosX( width / 2 - calc.x / 2 )
    imgui.Text(text)
end
function imgui.CenterTextDisabled(text)
    local width = imgui.GetWindowWidth()
    local calc = imgui.CalcTextSize(text)
    imgui.SetCursorPosX( width / 2 - calc.x / 2 )
    imgui.TextDisabled(text)
end
function imgui.CenterColorText(imgui_RGBA, text)
    imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
	imgui.TextColored(imgui_RGBA, text)
end
function imgui.CenterColumnText(text)
    imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
    imgui.Text(text)
end
function imgui.CenterColumnTextDisabled(text)
    imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
    imgui.TextDisabled(text)
end
function imgui.CenterColumnColorText(imgui_RGBA, text)
    imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
	imgui.TextColored(imgui_RGBA, text)
end
function imgui.CenterButton(text)
    local width = imgui.GetWindowWidth()
    local calc = imgui.CalcTextSize(text)
    imgui.SetCursorPosX( width / 2 - calc.x / 2 )
	if imgui.Button(text) then return true else return false end
end
function imgui.CenterSmallButton(text)
    local width = imgui.GetWindowWidth()
    local calc = imgui.CalcTextSize(text)
    imgui.SetCursorPosX( width / 2 - calc.x / 2 )
	if imgui.SmallButton(text) then return true else return false end
end
function imgui.CenterColumnButton(text)
	if text:find('(.+)##(.+)') then
		local text1, text2 = text:match('(.+)##(.+)')
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text1).x / 2)
	else
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
	end
    if imgui.Button(text) then
		return true
	else
		return false
	end
end
function imgui.CenterColumnSmallButton(text)
	if text:find('(.+)##(.+)') then
		local text1, text2 = text:match('(.+)##(.+)')
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text1).x / 2)
	else
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
	end
    if imgui.SmallButton(text) then
		return true
	else
		return false
	end
end
function imgui.CenterColumnRadioButtonIntPtr(text, arg1, arg2)
	if text:find('(.+)##(.+)') then
		local text1, text2 = text:match('(.+)##(.+)')
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text1).x / 2)
	else
		imgui.SetCursorPosX((imgui.GetColumnOffset() + (imgui.GetColumnWidth() / 2)) - imgui.CalcTextSize(text).x / 2)
	end
    if imgui.RadioButtonIntPtr(text, arg1, arg2) then
		return true
	else
		return false
	end
end
function imgui.ItemSelector(name, items, selected, fixedSize, dontDrawBorders)
    assert(items and #items > 1, 'items must be array of strings')
    assert(selected[0], 'Wrong argument #3. Selected must be "imgui.new.int"')
    local DL = imgui.GetWindowDrawList()
    local style = {
        rounding = imgui.GetStyle().FrameRounding,
        padding = imgui.GetStyle().FramePadding,
        col = {
            default = imgui.GetStyle().Colors[imgui.Col.Button],
            hovered = imgui.GetStyle().Colors[imgui.Col.ButtonHovered],
            active = imgui.GetStyle().Colors[imgui.Col.ButtonActive],
            text = imgui.GetStyle().Colors[imgui.Col.Text]
        }
    }
    local pos = imgui.GetCursorScreenPos()
    local start = pos
    local maxSize = 0
    for index, item in ipairs(items) do
        local textSize = imgui.CalcTextSize(item)
        local sizeX = (fixedSize or textSize.x) + style.padding.x * 2
        imgui.SetCursorScreenPos(pos)
        if imgui.InvisibleButton('##imguiSelector_'..item..'_'..tostring(index), imgui.ImVec2(sizeX, textSize.y + style.padding.y * 2)) then
            local old = selected[0]
            selected[0] = index
            return selected[0], old
        end
        DL:AddRectFilled(
            pos,
            imgui.ImVec2(pos.x + sizeX, pos.y + textSize.y + style.padding.y * 2),
            imgui.GetColorU32Vec4((selected[0] == index or imgui.IsItemActive()) and style.col.active or (imgui.IsItemHovered() and style.col.hovered or style.col.default)),
            style.rounding,
            (index == 1 and 5 or (index == #items and 10 or 0))
        )
        if index > 1 and not dontDrawBorders then DL:AddLine(imgui.ImVec2(pos.x, pos.y + style.padding.y), imgui.ImVec2(pos.x, pos.y + textSize.y + style.padding.y), imgui.GetColorU32Vec4(imgui.GetStyle().Colors[imgui.Col.Border]), 1) end
        DL:AddText(imgui.ImVec2(pos.x + sizeX / 2 - textSize.x / 2, pos.y + style.padding.y), imgui.GetColorU32Vec4(style.col.text), item)
        pos = imgui.ImVec2(pos.x + sizeX, pos.y)
    end
    DL:AddRect(start, imgui.ImVec2(pos.x, pos.y + imgui.CalcTextSize('A').y + style.padding.y * 2), imgui.GetColorU32Vec4(imgui.GetStyle().Colors[imgui.Col.Border]), imgui.GetStyle().FrameRounding, nil, imgui.GetStyle().FrameBorderSize)
    DL:AddText(imgui.ImVec2(pos.x + style.padding.x, pos.y + (imgui.CalcTextSize(name).y + style.padding.y * 2) / 2 - imgui.CalcTextSize(name).y / 2), imgui.GetColorU32Vec4(style.col.text), name)
end
function imgui.GetMiddleButtonX(count)
    local width = imgui.GetWindowContentRegionWidth() 
    local space = imgui.GetStyle().ItemSpacing.x
    return count == 1 and width or width/count - ((space * (count-1)) / count)
end
function safery_disable_cursor(gui)
	if not IS_MOBILE and not sampIsCursorActive() then gui.HideCursor = true else gui.HideCursor = false end
end
function apply_dark_theme()
	imgui.SwitchContext()
    imgui.GetStyle().WindowPadding = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().FramePadding = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().ItemSpacing = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().ItemInnerSpacing = imgui.ImVec2(2 * settings.ui.dpi, 2 * settings.ui.dpi)
    imgui.GetStyle().TouchExtraPadding = imgui.ImVec2(0, 0)
    imgui.GetStyle().IndentSpacing = 0
    imgui.GetStyle().ScrollbarSize = (IS_MOBILE and 15 or 10) * settings.ui.dpi
    imgui.GetStyle().GrabMinSize = 10 * settings.ui.dpi
    imgui.GetStyle().WindowBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().ChildBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().PopupBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().FrameBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().TabBorderSize = 1 * settings.ui.dpi
	imgui.GetStyle().WindowRounding = 8 * settings.ui.dpi
    imgui.GetStyle().ChildRounding = 8 * settings.ui.dpi
    imgui.GetStyle().FrameRounding = 8 * settings.ui.dpi
    imgui.GetStyle().PopupRounding = 8 * settings.ui.dpi
    imgui.GetStyle().ScrollbarRounding = 8 * settings.ui.dpi
    imgui.GetStyle().GrabRounding = 8 * settings.ui.dpi
    imgui.GetStyle().TabRounding = 8 * settings.ui.dpi
    imgui.GetStyle().WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().ButtonTextAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().SelectableTextAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().Colors[imgui.Col.Text]                   = imgui.ImVec4(1.00, 1.00, 1.00, 1.00)
    imgui.GetStyle().Colors[imgui.Col.TextDisabled]           = imgui.ImVec4(0.50, 0.50, 0.50, 1.00)
    imgui.GetStyle().Colors[imgui.Col.WindowBg]               = imgui.ImVec4(0.07, 0.07, 0.07, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ChildBg]                = imgui.ImVec4(0.07, 0.07, 0.07, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PopupBg]                = imgui.ImVec4(0.07, 0.07, 0.07, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Border]                 = imgui.ImVec4(0.25, 0.25, 0.26, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.BorderShadow]           = imgui.ImVec4(0.00, 0.00, 0.00, 0.00)
    imgui.GetStyle().Colors[imgui.Col.FrameBg]                = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.FrameBgHovered]         = imgui.ImVec4(0.25, 0.25, 0.26, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.FrameBgActive]          = imgui.ImVec4(0.25, 0.25, 0.26, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TitleBg]                = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TitleBgActive]          = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TitleBgCollapsed]       = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.MenuBarBg]              = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarBg]            = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarGrab]          = imgui.ImVec4(0.00, 0.00, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarGrabHovered]   = imgui.ImVec4(0.41, 0.41, 0.41, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarGrabActive]    = imgui.ImVec4(0.51, 0.51, 0.51, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.CheckMark]              = imgui.ImVec4(1.00, 1.00, 1.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SliderGrab]             = imgui.ImVec4(0.21, 0.20, 0.20, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SliderGrabActive]       = imgui.ImVec4(0.21, 0.20, 0.20, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Button]                 = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ButtonHovered]          = imgui.ImVec4(0.21, 0.20, 0.20, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ButtonActive]           = imgui.ImVec4(0.41, 0.41, 0.41, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Header]                 = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.HeaderHovered]          = imgui.ImVec4(0.20, 0.20, 0.20, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.HeaderActive]           = imgui.ImVec4(0.47, 0.47, 0.47, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Separator]              = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SeparatorHovered]       = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SeparatorActive]        = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ResizeGrip]             = imgui.ImVec4(1.00, 1.00, 1.00, 0.25)
    imgui.GetStyle().Colors[imgui.Col.ResizeGripHovered]      = imgui.ImVec4(1.00, 1.00, 1.00, 0.67)
    imgui.GetStyle().Colors[imgui.Col.ResizeGripActive]       = imgui.ImVec4(1.00, 1.00, 1.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Tab]                    = imgui.ImVec4(0.12, 0.12, 0.12, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabHovered]             = imgui.ImVec4(0.28, 0.28, 0.28, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabActive]              = imgui.ImVec4(0.30, 0.30, 0.30, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabUnfocused]           = imgui.ImVec4(0.07, 0.10, 0.15, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabUnfocusedActive]     = imgui.ImVec4(0.14, 0.26, 0.42, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotLines]              = imgui.ImVec4(0.61, 0.61, 0.61, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotLinesHovered]       = imgui.ImVec4(1.00, 0.43, 0.35, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotHistogram]          = imgui.ImVec4(0.90, 0.70, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotHistogramHovered]   = imgui.ImVec4(1.00, 0.60, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TextSelectedBg]         = imgui.ImVec4(1.00, 0.00, 0.00, 0.35)
    imgui.GetStyle().Colors[imgui.Col.DragDropTarget]         = imgui.ImVec4(1.00, 1.00, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.NavHighlight]           = imgui.ImVec4(0.26, 0.59, 0.98, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.NavWindowingHighlight]  = imgui.ImVec4(1.00, 1.00, 1.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.NavWindowingDimBg]      = imgui.ImVec4(0.80, 0.80, 0.80, 0.20)
    imgui.GetStyle().Colors[imgui.Col.ModalWindowDimBg]       = imgui.ImVec4(0.12, 0.12, 0.12, 0.9)
end
function apply_white_theme()
	imgui.SwitchContext()
    imgui.GetStyle().WindowPadding = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().FramePadding = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().ItemSpacing = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().ItemInnerSpacing = imgui.ImVec2(2 * settings.ui.dpi, 2 * settings.ui.dpi)
    imgui.GetStyle().TouchExtraPadding = imgui.ImVec2(0, 0)
    imgui.GetStyle().IndentSpacing = 0
    imgui.GetStyle().ScrollbarSize = (IS_MOBILE and 15 or 10) * settings.ui.dpi
    imgui.GetStyle().GrabMinSize = 10 * settings.ui.dpi
    imgui.GetStyle().WindowBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().ChildBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().PopupBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().FrameBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().TabBorderSize = 1 * settings.ui.dpi
	imgui.GetStyle().WindowRounding = 8 * settings.ui.dpi
    imgui.GetStyle().ChildRounding = 8 * settings.ui.dpi
    imgui.GetStyle().FrameRounding = 8 * settings.ui.dpi
    imgui.GetStyle().PopupRounding = 8 * settings.ui.dpi
    imgui.GetStyle().ScrollbarRounding = 8 * settings.ui.dpi
    imgui.GetStyle().GrabRounding = 8 * settings.ui.dpi
    imgui.GetStyle().TabRounding = 8 * settings.ui.dpi
    imgui.GetStyle().WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().ButtonTextAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().SelectableTextAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().Colors[imgui.Col.Text] = imgui.ImVec4(0.00, 0.00, 0.00, 1.00)
    imgui.GetStyle().Colors[imgui.Col.TextDisabled] = imgui.ImVec4(0.50, 0.50, 0.50, 1.00)
    imgui.GetStyle().Colors[imgui.Col.WindowBg] = imgui.ImVec4(0.94, 0.94, 0.94, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ChildBg] = imgui.ImVec4(0.00, 0.00, 0.00, 0.00)
    imgui.GetStyle().Colors[imgui.Col.PopupBg] = imgui.ImVec4(0.94, 0.94, 0.94, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Border] = imgui.ImVec4(0.43, 0.43, 0.50, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.BorderShadow] = imgui.ImVec4(0.00, 0.00, 0.00, 0.00)
    imgui.GetStyle().Colors[imgui.Col.FrameBg] = imgui.ImVec4(0.94, 0.94, 0.94, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.FrameBgHovered] = imgui.ImVec4(0.88, 1.00, 1.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.FrameBgActive] = imgui.ImVec4(0.80, 0.89, 0.97, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TitleBg] = imgui.ImVec4(0.94, 0.94, 0.94, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TitleBgActive] = imgui.ImVec4(0.94, 0.94, 0.94, settings.ui.transparent / 100) 
    imgui.GetStyle().Colors[imgui.Col.TitleBgCollapsed] = imgui.ImVec4(0.94, 0.94, 0.94, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.MenuBarBg] = imgui.ImVec4(0.94, 0.94, 0.94, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarBg] = imgui.ImVec4(0.02, 0.02, 0.02, 0.00)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarGrab] = imgui.ImVec4(0.31, 0.31, 0.31, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarGrabHovered] = imgui.ImVec4(0.41, 0.41, 0.41, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ScrollbarGrabActive] = imgui.ImVec4(0.51, 0.51, 0.51, settings.ui.transparent / 1000)
    imgui.GetStyle().Colors[imgui.Col.CheckMark] = imgui.ImVec4(0.20, 0.20, 0.20, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SliderGrab] = imgui.ImVec4(0.00, 0.48, 0.85, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SliderGrabActive] = imgui.ImVec4(0.80, 0.80, 0.80, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Button] = imgui.ImVec4(0.88, 0.88, 0.88, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ButtonHovered] = imgui.ImVec4(0.88, 1.00, 1.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ButtonActive] = imgui.ImVec4(0.80, 0.89, 0.97, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Header] = imgui.ImVec4(0.88, 0.88, 0.88, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.HeaderHovered] = imgui.ImVec4(0.88, 1.00, 1.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.HeaderActive] = imgui.ImVec4(0.80, 0.89, 0.97, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Separator] = imgui.ImVec4(0.43, 0.43, 0.50, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SeparatorHovered] = imgui.ImVec4(0.10, 0.40, 0.75, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.SeparatorActive] = imgui.ImVec4(0.10, 0.40, 0.75, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.ResizeGrip] = imgui.ImVec4(0.00, 0.00, 0.00, 0.25)
    imgui.GetStyle().Colors[imgui.Col.ResizeGripHovered] = imgui.ImVec4(0.00, 0.00, 0.00, 0.67)
    imgui.GetStyle().Colors[imgui.Col.ResizeGripActive] = imgui.ImVec4(0.00, 0.00, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.Tab] = imgui.ImVec4(0.88, 0.88, 0.88, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabHovered] = imgui.ImVec4(0.88, 1.00, 1.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabActive] = imgui.ImVec4(0.80, 0.89, 0.97, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabUnfocused] = imgui.ImVec4(0.07, 0.10, 0.15, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TabUnfocusedActive] = imgui.ImVec4(0.14, 0.26, 0.42, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotLines] = imgui.ImVec4(0.61, 0.61, 0.61, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotLinesHovered] = imgui.ImVec4(1.00, 0.43, 0.35, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotHistogram] = imgui.ImVec4(0.90, 0.70, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.PlotHistogramHovered] = imgui.ImVec4(1.00, 0.60, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.TextSelectedBg] = imgui.ImVec4(0.00, 0.47, 0.84, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.DragDropTarget] = imgui.ImVec4(1.00, 1.00, 0.00, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.NavHighlight] = imgui.ImVec4(0.26, 0.59, 0.98, settings.ui.transparent / 100)
    imgui.GetStyle().Colors[imgui.Col.NavWindowingHighlight] = imgui.ImVec4(1.00, 1.00, 1.00, 0.70)
    imgui.GetStyle().Colors[imgui.Col.NavWindowingDimBg] = imgui.ImVec4(0.80, 0.80, 0.80, 0.20)
    imgui.GetStyle().Colors[imgui.Col.ModalWindowDimBg] = imgui.ImVec4(0.80, 0.80, 0.80, 0.8)
end
function apply_moonmonet_theme()
	local generated_color = moon_monet.buildColors(settings.ui.moonmonet_color, 1.0, true)
	imgui.SwitchContext()
	imgui.GetStyle().WindowPadding = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().FramePadding = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().ItemSpacing = imgui.ImVec2(5 * settings.ui.dpi, 5 * settings.ui.dpi)
    imgui.GetStyle().ItemInnerSpacing = imgui.ImVec2(2 * settings.ui.dpi, 2 * settings.ui.dpi)
    imgui.GetStyle().TouchExtraPadding = imgui.ImVec2(0, 0)
    imgui.GetStyle().IndentSpacing = 0
    imgui.GetStyle().ScrollbarSize = (IS_MOBILE and 15 or 10) * settings.ui.dpi
    imgui.GetStyle().GrabMinSize = 10 * settings.ui.dpi
    imgui.GetStyle().WindowBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().ChildBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().PopupBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().FrameBorderSize = 1 * settings.ui.dpi
    imgui.GetStyle().TabBorderSize = 1 * settings.ui.dpi
	imgui.GetStyle().WindowRounding = 8 * settings.ui.dpi
    imgui.GetStyle().ChildRounding = 8 * settings.ui.dpi
    imgui.GetStyle().FrameRounding = 8 * settings.ui.dpi
    imgui.GetStyle().PopupRounding = 8 * settings.ui.dpi
    imgui.GetStyle().ScrollbarRounding = 8 * settings.ui.dpi
    imgui.GetStyle().GrabRounding = 8 * settings.ui.dpi
    imgui.GetStyle().TabRounding = 8 * settings.ui.dpi
    imgui.GetStyle().WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().ButtonTextAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().SelectableTextAlign = imgui.ImVec2(0.5, 0.5)
	imgui.GetStyle().Colors[imgui.Col.Text] = ColorAccentsAdapter(generated_color.accent2.color_50):as_vec4_orig()
	imgui.GetStyle().Colors[imgui.Col.TextDisabled] = ColorAccentsAdapter(generated_color.neutral1.color_600):as_vec4_orig()
	imgui.GetStyle().Colors[imgui.Col.WindowBg] = ColorAccentsAdapter(generated_color.accent2.color_900):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ChildBg] = ColorAccentsAdapter(generated_color.accent2.color_800):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.PopupBg] = ColorAccentsAdapter(generated_color.accent2.color_700):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.Border] = ColorAccentsAdapter(generated_color.accent1.color_200):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.Separator] = ColorAccentsAdapter(generated_color.accent1.color_200):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.BorderShadow] = imgui.ImVec4(0.00, 0.00, 0.00, 0.00)
	imgui.GetStyle().Colors[imgui.Col.FrameBg] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0x60):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.FrameBgHovered] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0x70):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.FrameBgActive] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0x50):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.TitleBg] = ColorAccentsAdapter(generated_color.accent2.color_700):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.TitleBgCollapsed] = ColorAccentsAdapter(generated_color.accent2.color_700):apply_alpha(0x7f):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.TitleBgActive] = ColorAccentsAdapter(generated_color.accent2.color_700):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.MenuBarBg] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0x91):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ScrollbarBg] = imgui.ImVec4(0,0,0,0)
	imgui.GetStyle().Colors[imgui.Col.ScrollbarGrab] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0x85):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ScrollbarGrabHovered] = ColorAccentsAdapter(generated_color.accent1.color_600):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ScrollbarGrabActive] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xb3):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.CheckMark] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.SliderGrab] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.SliderGrabActive] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0x80):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.Button] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ButtonHovered] = ColorAccentsAdapter(generated_color.accent1.color_200):apply_alpha(0xb3):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ButtonActive] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xb3):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.Tab] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.TabActive] = ColorAccentsAdapter(generated_color.accent1.color_200):apply_alpha(0xb3):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.TabHovered] = ColorAccentsAdapter(generated_color.accent1.color_200):apply_alpha(0xb3):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.Header] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.HeaderHovered] = ColorAccentsAdapter(generated_color.accent1.color_600):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.HeaderActive] = ColorAccentsAdapter(generated_color.accent1.color_600):apply_alpha(0xb3):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ResizeGrip] = ColorAccentsAdapter(generated_color.accent2.color_700):apply_alpha(0xcc):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ResizeGripHovered] = ColorAccentsAdapter(generated_color.accent2.color_700):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ResizeGripActive] = ColorAccentsAdapter(generated_color.accent2.color_700):apply_alpha(0xb3):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.PlotLines] = ColorAccentsAdapter(generated_color.accent2.color_600):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.PlotLinesHovered] = ColorAccentsAdapter(generated_color.accent1.color_600):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.PlotHistogram] = ColorAccentsAdapter(generated_color.accent2.color_600):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.PlotHistogramHovered] = ColorAccentsAdapter(generated_color.accent1.color_600):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.TextSelectedBg] = ColorAccentsAdapter(generated_color.accent1.color_600):as_vec4()
	imgui.GetStyle().Colors[imgui.Col.ModalWindowDimBg] = ColorAccentsAdapter(generated_color.accent1.color_200):apply_alpha(0x99):as_vec4_orig()
end
function argbToRgbNormalized(argb)
    local a = math.floor(argb / 0x1000000) % 0x100
    local r = math.floor(argb / 0x10000) % 0x100
    local g = math.floor(argb / 0x100) % 0x100
    local b = argb % 0x100
    local normalizedR = r / 255.0
    local normalizedG = g / 255.0
    local normalizedB = b / 255.0
    return {normalizedR, normalizedG, normalizedB}
end
function argbToHexWithoutAlpha(alpha, red, green, blue) return string.format("%02X%02X%02X", red, green, blue) end
function rgba_to_argb(rgba_color)
    local r = bit32.band(bit32.rshift(rgba_color, 24), 0xFF)
    local g = bit32.band(bit32.rshift(rgba_color, 16), 0xFF)
    local b = bit32.band(bit32.rshift(rgba_color, 8), 0xFF)
    local a = bit32.band(rgba_color, 0xFF)
    local argb_color = bit32.bor(bit32.lshift(a, 24), bit32.lshift(r, 16), bit32.lshift(g, 8), b)
    return argb_color
end
function join_argb(a, r, g, b)
    local argb = b 
    argb = bit.bor(argb, bit.lshift(g, 8))
    argb = bit.bor(argb, bit.lshift(r, 16))
    argb = bit.bor(argb, bit.lshift(a, 24))
    return argb
end
function explode_argb(argb)
    local a = bit.band(bit.rshift(argb, 24), 0xFF)
    local r = bit.band(bit.rshift(argb, 16), 0xFF)
    local g = bit.band(bit.rshift(argb, 8), 0xFF)
    local b = bit.band(argb, 0xFF)
    return a, r, g, b
end
function imguiToRgb(color) return {math.floor(color[0] * 255 + 0.5), math.floor(color[1] * 255 + 0.5), math.floor(color[2] * 255 + 0.5)} end
function rgba_to_hex(rgba)
    local r = bit.rshift(rgba, 24) % 256
    local g = bit.rshift(rgba, 16) % 256
    local b = bit.rshift(rgba, 8) % 256
    local a = rgba % 256
    return string.format("%02X%02X%02X", r, g, b)
end
function ARGBtoRGB(color) 
	return bit.band(color, 0xFFFFFF) 
end
function ColorAccentsAdapter(color)
    local a, r, g, b = explode_argb(color)
    local ret = {a = a, r = r, g = g, b = b}
    function ret:apply_alpha(alpha)
        self.a = alpha
        return self
    end
    function ret:as_u32() return join_argb(self.a, self.b, self.g, self.r) end
    function ret:as_vec4()
		local multiplier = (settings.ui.transparent or 100) / 100
		return imgui.ImVec4(self.r / 255, self.g / 255, self.b / 255, (self.a / 255) * multiplier)
    end
	function ret:as_vec4_orig()
		return imgui.ImVec4(self.r / 255, self.g / 255, self.b / 255, self.a / 255)
    end
    function ret:as_argb() return join_argb(self.a, self.r, self.g, self.b) end
    function ret:as_rgba() return join_argb(self.r, self.g, self.b, self.a) end
    function ret:as_chat()
        return string.format("%06X", ARGBtoRGB(join_argb(self.a, self.r, self.g, self.b)))
    end 
    return ret
end
function change_dpi() imgui.PushFont(MODULE.FONT) end
function getHelperIcon()
	local HELPER_ICONS = {
		police   = fa.BUILDING_SHIELD,
		fbi      = fa.BUILDING_SHIELD,
		army     = fa.BUILDING_SHIELD,
		prison   = fa.BUILDING_SHIELD,
		hospital = fa.HOSPITAL,
		smi      = fa.BUILDING_NGO,
		gov      = fa.BUILDING_COLUMNS,
		fd       = fa.HOTEL,
		mafia    = fa.TORII_GATE,
		ghetto   = fa.BUILDING_WHEAT,
		none     = fa.BUILDING_CIRCLE_XMARK
	}
	return HELPER_ICONS[settings.general.fraction_type] or fa.BUILDING
end
function getUserIcon()
	local USER_ICONS = {
		police   = fa.USER_NURSE,
		fbi      = fa.USER_NURSE,
		army     = fa.PERSON_MILITARY_RIFLE,
		prison   = fa.PERSON_MILITARY_RIFLE,
		hospital = fa.USER_DOCTOR,
		fd       = fa.USER_ASTRONAUT,
		lc       = fa.USER_TIE,
		ins      = fa.USER_TIE,
		mafia    = fa.USER_NINJA,
		ghetto   = fa.USER_NINJA
	}
	return USER_ICONS[settings.general.fraction_type] or fa.USER
end
function clamp_input_cursor(text, position)
	position = math.max(0, math.min(tonumber(position) or #text, #text))
	while position > 0 and text:byte(position + 1) and text:byte(position + 1) >= 128 and text:byte(position + 1) < 192 do position = position - 1 end
	return position
end
function get_cursor_input_state(buffer)
	local state
	if ffi.cast('void*', buffer) == ffi.cast('void*', MODULE.Binder.input_text) then
		state, buffer = MODULE.INPUT.binder, MODULE.Binder.input_text
	elseif ffi.cast('void*', buffer) == ffi.cast('void*', MODULE.SmiEdit.input_edit_text) then
		state, buffer = MODULE.INPUT.smi, MODULE.SmiEdit.input_edit_text
	else
		return
	end
	local text = ffi.string(buffer)
	if state.buffer ~= buffer or state.text ~= text then
		if state.buffer ~= buffer then state.active = false end
		state.buffer = buffer
		state.text = text
		state.cursor = #text
		state.selection_start = #text
		state.selection_end = #text
		state.pending = true
		state.sync_text = state.active
	end
	return state
end
function set_cursor_input_text(buffer, text, cursor)
	if #text >= ffi.sizeof(buffer) then
		msg('Недостаточно места в поле для вставки текста.')
		return false
	end
	local state = get_cursor_input_state(buffer)
	if not state then return false end
	imgui.StrCopy(buffer, text)
	state.text = text
	state.cursor = clamp_input_cursor(text, cursor)
	state.selection_start = state.cursor
	state.selection_end = state.cursor
	state.pending = true
	state.sync_text = state.active
	return true
end
function backspace_at_cursor(buffer)
	local state = get_cursor_input_state(buffer)
	if not state then return false end
	local text = state.text
	local first = clamp_input_cursor(text, math.min(state.selection_start, state.selection_end))
	local last = clamp_input_cursor(text, math.max(state.selection_start, state.selection_end))
	if first == last then
		last = clamp_input_cursor(text, state.cursor)
		if last == 0 then return false end
		first = clamp_input_cursor(text, last - 1)
	end
	return set_cursor_input_text(buffer, text:sub(1, first) .. text:sub(last + 1), first)
end
function insert_to_cursor(insert_text, buffer)
	local state = get_cursor_input_state(buffer)
	if not state then return false end
	local first = clamp_input_cursor(state.text, math.min(state.selection_start, state.selection_end))
	local last = clamp_input_cursor(state.text, math.max(state.selection_start, state.selection_end))
	local text = state.text:sub(1, first) .. insert_text .. state.text:sub(last + 1)
	return set_cursor_input_text(buffer, text, first + #insert_text)
end
-------------------------------------------- NETWORKING --------------------------------------------
function asyncHttpRequest(method, url, args, resolve, reject)
    local thread_code = [[
        return function (method, url, args, is_mobile)
            local requests = require 'requests'
			if is_mobile then
				local effil = require 'effil'
				if type(args) == "userdata" then args = effil.dump(args) end
			end
            local result, response = pcall(requests.request, method, url, args)
            if result then
                response.json, response.xml = nil, nil
                return true, response
            else
                return false, response
            end
        end
    ]]
    local thread_func = assert(loadstring(thread_code))()
    local request_thread = effil.thread(thread_func)(method, url, args, IS_MOBILE)
    resolve = resolve or function(...) end
	reject = reject or function(...) end
    lua_thread.create(function()
        local runner = request_thread
        while true do
            local status, err = runner:status()
            if not err then
                if status == 'completed' then
                    local result, response = runner:get()
                    if result then resolve(response) else reject(response) end
                    return
                elseif status == 'canceled' then
                    return reject(status)
                end
            else
                return reject(err)
            end
            wait(0)
        end
    end)
end
-------------------------------------------- ANALYTICHS --------------------------------------------
function getHWID()
	if IS_MOBILE then
		local success, id = pcall(function()
			local envu = require("android.jnienv-util")
			envu.LooperPrepare()
			local activity = require("android.jni-raw").activity
			local contentResolver = envu.CallObjectMethod(
				activity,
				"getContentResolver",
				"()Landroid/content/ContentResolver;"
			)
			local ANDROID_ID = envu.GetStaticObjectField(
				"android/provider/Settings$Secure",
				"ANDROID_ID",
				"Ljava/lang/String;"
			)
			local jstr = envu.CallStaticObjectMethod(
				"android/provider/Settings$Secure",
				"getString",
				"(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;",
				contentResolver,
				ANDROID_ID
			)
			local android_id = envu.FromJString(jstr)
			return android_id
		end)
		if success then return id end
	else
		-- Согл это не норм для уникальности, но на первое время сойдет
		local success, id = pcall(function()
			ffi.cdef[[
				int __stdcall GetVolumeInformationA(
						const char* lpRootPathName,
						char* lpVolumeNameBuffer,
						uint32_t nVolumeNameSize,
						uint32_t* lpVolumeSerialNumber,
						uint32_t* lpMaximumComponentLength,
						uint32_t* lpFileSystemFlags,
						char* lpFileSystemNameBuffer,
						uint32_t nFileSystemNameSize
				);
				]]
			local serial = ffi.new("unsigned long[1]", 0)
			ffi.C.GetVolumeInformationA(nil, nil, 0, serial, nil, nil, nil, 0)
			return serial[0]
		end)
		if success then return string.format("%08X", id) end
	end
	return 'Unknown'
end
function sendAnalytics()
	asyncHttpRequest(
		"POST",
        "https://api.mtgmods.com/v1/usage/launch",
        {
            headers = {
                ["Content-Type"] = "application/json"
            },
            data = safe_encode_json({
                version = thisScript().version,
                hwid = getHWID(),
                server = tonumber(getServerNumber()),
				mode = settings.general.fraction_type,
                device = IS_MOBILE and "MOBILE" or "PC"
            }),
            timeout = 5
        }
    )
end
function load_users()
	asyncHttpRequest('GET', 'https://api.mtgmods.com/v1/license/game-accounts/public-list', {timeout = 5}, function(response)
		if response.status_code ~= 200 then return end
		local ok, accounts = pcall(decodeJson, response.text)
		if not ok or type(accounts) ~= 'table' then return end

		local users = {}
		for _, account in ipairs(accounts) do
			if type(account) == 'string' then
				local server, nick = account:match('^%[(%d+)%]([%w_]+)$')
				server = tonumber(server)
				if server and server > 0 then
					users[nick] = users[nick] or {}
					users[nick][server] = true
				end
			end
		end
		MODULE.VIP_USERS = users
	end)
end
------------------------------------------ PC KEY ACTIONS ------------------------------------------
if not IS_MOBILE then
	function onWindowMessage(message, wparam, lparam)
		if message == 0x100 and settings.general.scoreboard then
			if wparam == VK_TAB and not isKeyDown(VK_TAB) then
				MODULE.Scoreboard.Window[0] = not MODULE.Scoreboard.Window[0]
				consumeWindowMessage(true, false)
			end
		end
		if message == 0x101 then
			if wparam == VK_ESCAPE and MODULE.Main.Window[0] then
				consumeWindowMessage(true, false)
				MODULE.Main.Window[0] = false
			end
			if wparam == VK_ESCAPE and MODULE.Scoreboard.Window[0] then
				consumeWindowMessage(true, false)
				MODULE.Scoreboard.Window[0] = false
			end
			if wparam == 13 and MODULE.SmiEdit.Window[0] then
				consumeWindowMessage(true, false)
				send_editor_ad()
			end
		end
		if hotkey_ok and not isMode('') then
			if message == 641 or msg == 642 or lparam == -1073741809 then hotkey.ActiveKeys = {} end
			if message == 0x0005 then hotkey.ActiveKeys = {} end
		end
	end	
end
imgui.OnFrame(
	function() return not IS_LAUNCHER_EDITION and MODULE.FreeLimitWindow end,
	function()
		local title = fa.TRIANGLE_EXCLAMATION .. u8' Бесплатная версия хелпера ' .. fa.TRIANGLE_EXCLAMATION .. '##free_limit'
		if not imgui.IsPopupOpen(title) then imgui.OpenPopup(title) end
		imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
		if imgui.BeginPopupModal(title, nil, imgui.WindowFlags.NoMove + imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoScrollbar) then
			change_dpi()
			imgui.TextWrapped(u8'Вы попытались использовать функцию, которая недоступна (или ограничена, и вы превысили лимит) в бесплатной версии хелпера!\n\nВы можете приобрести платную подписку MTGVIP, чтобы получить доступ ко всем функциям без ограничений!')
			imgui.Separator()
			local close = imgui.Button(fa.CIRCLE_XMARK .. u8' Закрыть', imgui.ImVec2(180 * settings.ui.dpi, 25 * settings.ui.dpi))
			imgui.SameLine()
			local buy = imgui.Button(fa.CROWN .. u8' Подписка MTGVIP', imgui.ImVec2(180 * settings.ui.dpi, 25 * settings.ui.dpi))
			if close or buy then
				MODULE.FreeLimitWindow = false
				imgui.CloseCurrentPopup()
				if buy then openLink('https://mtgmods.com/vip') end
			end
			imgui.PopFont()
			imgui.EndPopup()
		end
	end
)

-------------------------------------------- TERMINATE ---------------------------------------------
function onScriptTerminate(script, game_quit)
    if script == thisScript() and not game_quit then
		if MODULE.CamHack.active then camhack_off() end
		if MODULE.NightVision then setNightVision(false) end
		if MODULE.InfraredVision then setInfraredVision(false) end
		if MODULE.AutoDoor.key_down then setVirtualKeyDown(72, false) end
		if not reload_script then
			msg('Произошла неизвестная ошибка, хелпер приостановил свою работу!')
			msg('Используйте ' .. message_color_hex .. (IS_MOBILE and '/mods' or 'CTRL {ffffff}+ ' .. message_color_hex .. 'R') .. ' {ffffff}чтобы перезапустить хелпер.')
		end
    end
end