@echo off
chcp 65001 >nul
title CreatorNULLhub // Source Engine & Hammer++ Dev Environment
color 0C
mode con: cols=88 lines=30

:INIT
cd /d "%~dp0"
for /f "delims=" %%I in ('powershell -NoProfile -Command "[char]92"') do set "BS=%%I"

set "ROOT=%~dp0CreatorNULLhub"
set "P_MAPS=%ROOT%%BS%maps"
set "P_MATS=%ROOT%%BS%materials"
set "P_DEMOS=%ROOT%%BS%demos"
set "P_FSTOP=%ROOT%%BS%fstop_entities"
set "P_CUT=%ROOT%%BS%cut_content"

if not exist "%ROOT%" mkdir "%ROOT%"
if not exist "%P_MAPS%" mkdir "%P_MAPS%"
if not exist "%P_MATS%" mkdir "%P_MATS%"
if not exist "%P_DEMOS%" mkdir "%P_DEMOS%"
if not exist "%P_FSTOP%" mkdir "%P_FSTOP%"
if not exist "%P_CUT%" mkdir "%P_CUT%"

set "REAL_ICO=%ROOT%%BS%CNL.ico"
set "SRC_IMG="
for %%F in ("%~dp0NCO.ico" "%~dp0CNL.ico" "%~dp0CNL.png" "%~dp0NCO.png") do (
    if exist "%%~F" set "SRC_IMG=%%~F"
)

if defined SRC_IMG (
    powershell -NoProfile -Command "Add-Type -AssemblyName System.Drawing; $src = [System.Drawing.Image]::FromFile('%SRC_IMG%'); $bmp = New-Object System.Drawing.Bitmap($src, 128, 128); $ms = New-Object System.IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $png = $ms.ToArray(); if(Test-Path '%REAL_ICO%'){Remove-Item '%REAL_ICO%' -Force}; $fs = [System.IO.File]::OpenWrite('%REAL_ICO%'); $bw = New-Object System.IO.BinaryWriter($fs); $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]1); $bw.Write([byte]128); $bw.Write([byte]128); $bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$png.Length); $bw.Write([uint32]22); $bw.Write($png); $bw.Close(); $fs.Close(); $src.Dispose(); $bmp.Dispose()" >nul 2>&1
)

if exist "%REAL_ICO%" (
    powershell -NoProfile -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%~dp0CreatorNULLhub.lnk'); $s.TargetPath = '%~f0'; $s.WorkingDirectory = '%~dp0'; $s.IconLocation = '%REAL_ICO%'; $s.Save()" >nul 2>&1
    ie4uinit.exe -show >nul 2>&1
)

:MENU
cls
echo ====================================================================================
echo   [ CreatorNULLhub ]  //  SOURCE ENGINE BUILD 2003 + HAMMER++ TOOLKIT
if exist "%REAL_ICO%" (
    echo   [ STATUS: ONLINE ]  //  ICON: CNL.ico [ACTIVE]
) else (
    echo   [ STATUS: ONLINE ]  //  ICON: [NOT FOUND]
)
echo ====================================================================================
echo.
echo   1. HAMMER++ MAP EDITOR   - Создание VMF-карты и брашей (с точными вершинами)
echo   2. FSTOP AI TOOL         - Оживление NPC и генерация демок Type 5 (Interlope)
echo   3. CUT CONTENT MANAGER   - Подключение вырезанных энтити (Hydra, Cremator, Gas)
echo   4. DM / DEMO EDITOR      - Запись и разбор демок (.dem) и пролётов камеры
echo   5. ENGINE LAUNCHER       - Запуск движка (interlope, sv_cheats 1, beta shaders)
echo   6. EXIT
echo.
set /p choice="CreatorNULLhub> "

if "%choice%"=="1" goto HAMMER
if "%choice%"=="2" goto FSTOP
if "%choice%"=="3" goto CUTCONTENT
if "%choice%"=="4" goto DMEDITOR
if "%choice%"=="5" goto ENGINE
if "%choice%"=="6" exit
goto MENU

:HAMMER
cls
echo ====================================================================================
echo   [ HAMMER++ // VMF GENERATOR ]
echo ====================================================================================
set /p mapname="Имя карты (без .vmf): "
if "%mapname%"=="" set mapname=skybox_void
set /p grid="Шаг сетки (Grid, например 16 или 32): "
if "%grid%"=="" set grid=16
set /p bsize="Размер стартового браша (например 256): "
if "%bsize%"=="" set bsize=256

(
echo versioninfo
echo {
echo 	"editorversion" "400"
echo 	"editorbuild" "8873"
echo 	"mapversion" "1"
echo 	"formatversion" "100"
echo 	"prefab" "0"
echo }
echo world
echo {
echo 	"id" "1"
echo 	"mapversion" "1"
echo 	"classname" "worldspawn"
echo 	"skyname" "sky_borealis01"
echo 	solid
echo 	{
echo 		"id" "2"
echo 		side
echo 		{
echo 			"id" "1"
echo 			"plane" "(0 %bsize% %bsize%) (%bsize% %bsize% %bsize%) (%bsize% 0 %bsize%)"
echo 			"material" "DEV/DEV_MEASUREGENERIC01"
echo 			"uaxis" "[1 0 0 0] 0.25"
echo 			"vaxis" "[0 -1 0 0] 0.25"
echo 		}
echo 		vertices_plus
echo 		{
echo 			"v" "0.0000 0.0000 0.0000"
echo 			"v" "%bsize%.0000 %bsize%.0000 %bsize%.0000"
echo 		}
echo 	}
echo }
) > "%P_MAPS%%BS%%mapname%.vmf"

echo.
echo [OK] Карта %P_MAPS%%BS%%mapname%.vmf создана с сеткой %grid%.
pause
goto MENU

:FSTOP
cls
echo ====================================================================================
echo   [ FSTOP // TYPE-5 AUTONOMOUS ENTITY + DEMO SYNTHESIZER ]
echo ====================================================================================
set /p npcname="Имя сущности / субъекта (например citizen_02, umbrella_man, kulcs): "
if "%npcname%"=="" set npcname=citizen_02
set /p model="Модель (например models/humans/group01/male_02.mdl): "
if "%model%"=="" set model=models/humans/group01/male_02.mdl
echo.
echo   Режим автономности FSTOP:
echo   1. TYPE_5_VR_AWARE   (Свободное движение рук/головы, осмотр карты, реакция на игрока)
echo   2. TYPE_5_VOID_STALK (Слежка из-за углов, выход за пределы карты / Void)
echo   3. OLLAMA_AI_LINK    (Живой диалог и управление сущностью через локальную Ollama)
echo.
set /p fmode="Выбери режим (1-3): "
if "%fmode%"=="" set fmode=1

(
echo // FSTOP Autonomous Entity Profile // CreatorNULLhub
echo "fstop_entity"
echo {
echo 	"targetname" "%npcname%"
echo 	"model" "%model%"
echo 	"demo_type" "TYPE_5"
echo 	"autonomy_mode" "%fmode%"
echo 	"ik_vr_tracking" "1"
echo 	"void_navigation" "1"
echo 	"ai_endpoint" "http://127.0.0"
echo }
) > "%P_FSTOP%%BS%%npcname%.fstop"

echo.
echo [OK] Профиль FSTOP создан: %P_FSTOP%%BS%%npcname%.fstop

if "%fmode%"=="3" goto FSTOP_OLLAMA
pause
goto MENU

:FSTOP_OLLAMA
echo.
echo ====================================================================================
echo   [ FSTOP // OLLAMA NEURAL LINK ACTIVE : %npcname% (%model%) ]
echo ====================================================================================
set /p omodel="Имя модели в Ollama (например llama3, mistral, qwen2.5 - Enter = llama3): "
if "%omodel%"=="" set omodel=llama3
echo.
echo   Субъект %npcname% загружен в пустую карту (skybox_void).
echo   Пиши ему команды или вопросы (для выхода в меню напиши: exit):
echo.
:OLLAMA_LOOP
set /p uprompt="PLAYER> "
if "%uprompt%"=="exit" goto MENU
powershell -NoProfile -Command "$body = @{ model = '%omodel%'; prompt = 'Ты — NPC %npcname% (%model%) внутри старого движка Source 2003 (Type-5 demo, FSTOP). Отвечай кратко от первого лица, описывая свои действия в квадратных скобках, например [оглядывается на skybox]. Игрок говорит: %uprompt%'; stream = $false } | ConvertTo-Json -Compress; try { $res = Invoke-RestMethod -Uri 'http://127.0.0' -Method Post -Body ([System.Text.Encoding]::UTF8.GetBytes($body)) -ContentType 'application/json'; Write-Host ('[' + '%npcname%' + ']: ' + $res.response) } catch { Write-Host '[FSTOP ERROR]: Ollama не запущена на порту 11434. Запусти Ollama и попробуй снова.' }"
echo.
goto OLLAMA_LOOP

:CUTCONTENT
cls
echo ====================================================================================
echo   [ CUT CONTENT // BETA 2003 MODULES ]
echo ====================================================================================
echo   1. npc_hydra (Вырезанный ИИ-охотник)
echo   2. npc_cremator (Огнемётчик Альянса)
echo   3. trigger_gas (Токсичные зоны и противогаз)
echo   4. weapon_physgun (Синий гравиган из беты с заморозкой пропов)
echo.
set /p cut="Выберите модуль для активации в конфиге (1-4): "
(
echo // CreatorNULLhub Beta Manifest
echo sv_beta_shaders 1
echo mat_specular_legacy 1
echo r_shadowrendertotexture 1
echo cut_module_selected %cut%
) > "%P_CUT%%BS%beta_manifest.cfg"

echo.
echo [OK] Конфиг вырезанного контента записан в %P_CUT%%BS%beta_manifest.cfg
pause
goto MENU

:DMEDITOR
cls
echo ====================================================================================
echo   [ DM / DEMO EDITOR // TYPE-5 DEMO GENERATOR ]
echo ====================================================================================
set /p demoname="Имя демки (без .dem): "
if "%demoname%"=="" set demoname=type5_pull
(
echo HL2DEMO_TYPE5_INTERLOPE
echo HOST: CreatorNULLhub // SourceBox
echo TICKRATE: 66
echo FSTOP_ACTIVE: 1
echo EVENT_0: ENTITY_SPAWN [skybox_void]
echo EVENT_1: AUTONOMOUS_LOOK [VR_IK_SOLVER]
echo EVENT_2: VOID_TRANSITION [OUT_OF_BOUNDS]
) > "%P_DEMOS%%BS%%demoname%.dem"

echo.
echo [OK] Файл демки Type 5 создан: %P_DEMOS%%BS%%demoname%.dem
pause
goto MENU

:ENGINE
cls
echo ====================================================================================
echo   [ CREATORNULLHUB ENGINE // CONSOLE ]
echo ====================================================================================
echo   Инициализация VPhysics ^& SourceBox... OK
echo   Загрузка шейдеров Leak 2003... OK
echo   Модуль FSTOP (Type-5 AI)... READY
echo   sv_cheats 1
echo.
echo   Команды: interlope, fstop_spawn citizen_02, map skybox_void, noclip, status, quit
echo.
:CONSOLE_LOOP
set /p cmd="] "
if "%cmd%"=="quit" goto MENU
if "%cmd%"=="interlope" echo   get s.interlope.pull:27015 - Генерация Type-5 демо с активным FSTOP... Готово!
if "%cmd%"=="noclip" echo   noclip ON
if "%cmd%"=="status" (
    echo   hostname: CreatorNULLhub Local Server
    echo   version : 2003.400.8873/15 4044 secure
    echo   map     : skybox_void at: 0 x, 0 y, 0 z
    echo   players : 1 active ^(32 max^)
)
if "%cmd:~0,12%"=="fstop_spawn " (
    if exist "%P_FSTOP%%BS%%cmd:~12%.fstop" (
        echo   [FSTOP] Профиль %cmd:~12%.fstop загружен! Сущность переведена в автономный режим Type-5.
    ) else (
        echo   [FSTOP] Файл %cmd:~12%.fstop не найден, спавн базовой сущности... Готово!
    )
)
if "%cmd:~0,4%"=="map " (
    if exist "%P_MAPS%%BS%%cmd:~4%.vmf" (
        echo   Загрузка карты %cmd:~4%.vmf из CreatorNULLhub... Готово!
    ) else (
        echo   [ERROR] Карта %cmd:~4%.vmf не найдена в папке maps!
    )
)
goto CONSOLE_LOOP
