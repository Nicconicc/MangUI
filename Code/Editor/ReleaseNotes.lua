local _,M=...
local locales={enUS=1,zhCN=2,zhTW=3,deDE=4,frFR=5,esES=6,esMX=6,itIT=7,ptBR=8,ruRU=9,koKR=10}
local titles={"Release notes","更新日志","更新日誌","Versionshinweise","Notes de version","Notas de versión","Note di versione","Notas da versão","Примечания к версиям","업데이트 내역"}
local releases={
{1294,"2026/12/30",table.concat({
    "Fixed target of target debuff stacks. Counts now match target debuffs and appear above the cooldown overlay.",
    "修复目标的目标 Debuff 层数显示，数字样式与目标 Debuff 一致，显示在冷却遮罩上方。",
    "修正目標的目標 Debuff 層數顯示，數字樣式與目標 Debuff 一致，顯示在冷卻遮罩上方。",
    "Die Stapel der Schwächungen des Zielziels erscheinen wie beim Ziel über der Abklinganzeige.",
    "Les cumuls des affaiblissements de la cible de la cible s’affichent au-dessus du temps de recharge, comme pour la cible.",
    "Las acumulaciones del objetivo de tu objetivo se muestran sobre la recarga igual que las de tu objetivo.",
    "Le cariche dei debuff del bersaglio del bersaglio appaiono sopra la ricarica come per il bersaglio.",
    "As pilhas dos efeitos negativos do alvo do alvo aparecem sobre a recarga como no alvo.",
    "Количество эффектов на цели цели отображается поверх индикатора восстановления в стиле цели.",
    "대상의 대상 약화 효과 중첩이 대상과 같은 모양으로 재사용 대기시간 표시 위에 나타납니다."
 },"|")},
{1293,"2026/12/28",table.concat({
    "Chat TTS detects the Windows MangUI TTS engine and shows playback status.","聊天TTS支持识别 Windows 版 MangUI TTS 引擎并显示播放状态。","聊天TTS支援辨識 Windows 版 MangUI TTS 引擎並顯示播放狀態。","Chat erkennt MangUI TTS für Windows und zeigt den Wiedergabestatus.","Le chat détecte MangUI TTS sous Windows et indique l’état de lecture.","El chat detecta MangUI TTS para Windows y muestra el estado de reproducción.","La chat rileva MangUI TTS per Windows e mostra lo stato audio.","O chat detecta MangUI TTS no Windows e mostra o estado de reprodução.","Чат определяет MangUI TTS для Windows и показывает статус воспроизведения.","Windows용 MangUI TTS를 감지하고 재생 상태를 표시합니다."
 },"|")},
{1292,"2026/12/28",table.concat({
    "Chat TTS now defaults to Current race. Skyborne shares Blood Elf voices on Forever.","聊天TTS默认选择「当前种族」。无限服 Skyborne 与血精灵共用男女音色。","聊天TTS預設選擇「目前種族」。無限服 Skyborne 與血精靈共用男女音色。","Die Chat-Sprachausgabe verwendet standardmäßig das aktuelle Volk. Skyborne nutzen auf Forever Blutelfenstimmen.","La lecture du chat utilise la race actuelle par défaut. Les Skyborne partagent les voix des elfes de sang sur Forever.","La lectura del chat usa la raza actual por defecto. Los Skyborne comparten las voces de elfo de sangre en Forever.","La lettura della chat usa la razza attuale. Su Forever gli Skyborne usano le voci degli Elfi del Sangue.","A leitura do chat usa a raça atual por padrão. Skyborne usam as vozes dos elfos sangrentos no Forever.","По умолчанию чат использует текущую расу. На Forever Skyborne используют голоса эльфов крови.","채팅 음성 변환의 기본값은 현재 종족입니다. Forever에서 Skyborne은 블러드 엘프 음성을 사용합니다."
 },"|")},
{1291,"2026/12/28",table.concat({
    "Fixed overlapping text in the Chat TTS fallback voice dropdown.",
    "修复聊天TTS中「备用音色」标题与选中音色文字重叠的问题。",
    "修正聊天TTS中「備用音色」標題與所選音色文字重疊的問題。",
    "Überlappenden Text bei der Ersatzstimme der Chat-Sprachausgabe korrigiert.",
    "Correction du chevauchement du texte dans le menu de la voix de secours du chat.",
    "Se corrigió el texto superpuesto en el selector de voz alternativa del chat.",
    "Corretto il testo sovrapposto nel menu della voce di riserva della chat.",
    "Corrigida a sobreposição de texto no seletor de voz alternativa do chat.",
    "Исправлено наложение текста в меню выбора запасного голоса для чата.",
    "채팅 음성 변환의 기본 음성 메뉴에서 글자가 겹치는 문제를 수정했습니다."
 },"|")},
{1290,"2026/12/28",table.concat({
    "Chat TTS reads 12 channels with 30 local voices. Adjust speed from 0.8 to 1.5. Requires MangUI Chat TTS.",
    "新增聊天TTS，默认朗读 12 个频道，支持 30 种本地音色和 0.8 至 1.5 倍语速。需运行 MangUI Chat TTS 服务。",
    "新增聊天TTS，預設朗讀 12 個頻道，支援 30 種本機音色和 0.8 至 1.5 倍語速。需執行 MangUI Chat TTS。",
    "Chat-Sprachausgabe für 12 Kanäle mit 30 Stimmen und Tempo 0,8 bis 1,5. Benötigt MangUI Chat TTS.",
    "Lecture de 12 canaux avec 30 voix et un débit de 0,8 à 1,5. Nécessite MangUI Chat TTS.",
    "Lectura de 12 canales con 30 voces y velocidad de 0,8 a 1,5. Requiere MangUI Chat TTS.",
    "Lettura di 12 canali con 30 voci e velocità da 0,8 a 1,5. Richiede MangUI Chat TTS.",
    "Leitura de 12 canais com 30 vozes e velocidade de 0,8 a 1,5. Requer MangUI Chat TTS.",
    "Озвучка 12 каналов, 30 голосов, скорость от 0,8 до 1,5. Требуется MangUI Chat TTS.",
    "채팅 12개 채널과 음성 30종, 속도 0.8~1.5배를 지원합니다. MangUI Chat TTS가 필요합니다."
 },"|")},
{1289,"2026/12/28",table.concat({
    "Moved Voice Enhancement from Utilities to Voice and renamed the overview row to Voice module. Existing voice settings are retained.",
    "人声增强由辅助移至语音。总览改为「语音模块」，保留原有人声设置。",
    "人聲增強由輔助移至語音。總覽改為「語音模組」，保留原有人聲設定。",
    "Die Kampfsprachen wurden von den Hilfsfunktionen zu Stimmen verschoben. Einstellungen bleiben erhalten.",
    "Les voix de combat passent des utilitaires au module vocal. Les réglages sont conservés.",
    "Las voces de combate pasan de Utilidades a Voz. Los ajustes se conservan.",
    "Le voci di combattimento passano da Utilità a Voce. Le impostazioni vengono conservate.",
    "As vozes de combate passam de Utilitários para Voz. As configurações são preservadas.",
    "Боевые голоса перенесены из утилит в модуль озвучки. Настройки сохранены.",
    "전투 음성 강화가 보조에서 음성으로 이동합니다. 기존 설정은 유지됩니다."
 },"|")},
{1288,"2026/12/28",table.concat({
    "The overview displays each module’s add-on name.~Download guidance appears when any module is not loaded, and module changes apply after reloading.",
    "总览显示各模块的插件名。~任一模块未加载时显示手动下载提示，模块开关在重载界面后生效。",
    "總覽顯示各模組的插件名稱。~任一模組未載入時顯示手動下載提示，模組開關在重載介面後生效。",
    "Die Übersicht zeigt die Add-on-Namen aller Module.~Downloadhinweise erscheinen bei nicht geladenen Modulen. Änderungen gelten nach dem Neuladen.",
    "La vue d’ensemble affiche le nom de chaque extension.~Une indication de téléchargement apparaît si un module n’est pas chargé. Rechargez pour appliquer les changements.",
    "El resumen muestra el nombre de cada complemento.~Si algún módulo no está cargado se indica cómo descargarlo. Recarga la interfaz para aplicar cambios.",
    "La panoramica mostra i nomi degli add-on.~Se un modulo non è caricato viene mostrata l’indicazione per scaricarlo. Ricarica per applicare le modifiche.",
    "A visão geral mostra os nomes dos addons.~Se algum módulo não estiver carregado, uma orientação de download será exibida. Recarregue para aplicar as alterações.",
    "В обзоре отображаются названия дополнений.~Если модуль не загружен, показывается подсказка по загрузке. Изменения применяются после перезагрузки.",
    "개요에 각 모듈의 애드온 이름을 표시합니다.~모듈이 로드되지 않으면 다운로드 안내가 표시되며, 변경 사항은 UI를 다시 불러온 후 적용됩니다."
 },"|")},
{1287,"2026/12/28",table.concat({
    "The overview shows add-on names and explains how to download missing modules and apply changes.",
    "总览显示各模块的插件名，并补充手动下载与重载提示。",
    "總覽顯示各模組的插件名稱，並補充手動下載與重載提示。",
    "Die Übersicht zeigt Add-on-Namen und Hinweise zum Download und Neuladen.",
    "La vue d’ensemble affiche les noms des extensions et les indications de téléchargement et de rechargement.",
    "El resumen muestra los nombres de los complementos y las indicaciones de descarga y recarga.",
    "La panoramica mostra i nomi degli add-on e le indicazioni per scaricarli e ricaricare l’interfaccia.",
    "A visão geral mostra os nomes dos addons e orientações de download e recarga.",
    "В обзоре показаны названия дополнений и подсказки по загрузке и перезагрузке.",
    "개요에 애드온 이름과 다운로드 및 UI 다시 불러오기 안내를 표시합니다."
 },"|")},
{1286,"2026/12/28",table.concat({
    "Added low-health color, threshold and color selection to the minimal target frame.~Fixed oversized status bar texture previews in settings.~Added English and Chinese male gnome and draenei voices for Forever boss and class alerts, with independent selection.~Fixed general buff voice alerts missing during combat on Forever and delayed announcements after combat.~Removed target low-health voice alerts while retaining the threshold and custom color.",
    "极简目标框体新增低生命值变色、阈值和颜色设置。~修复设置窗口进度条材质预览过高。~无限服首领和职业语音新增中英文侏儒男声与德莱尼男声，可分别选择音色。~修复无限服战斗中通用增益语音漏播及脱战后补播。~移除目标低生命值语音，保留阈值和自定义颜色。",
    "極簡目標框架新增低生命值變色、門檻和顏色設定。~修正設定視窗進度條材質預覽過高。~無限服首領和職業語音新增中英文地精男聲與德萊尼男聲，可分別選擇音色。~修正無限服戰鬥中通用增益語音漏播及脫戰後補播。~移除目標低生命值語音，保留門檻和自訂顏色。",
    "Für das minimale Zielbild wurden Einstellungen für niedrige Gesundheit, Schwelle und Farbe ergänzt.~Zu hohe Texturvorschauen in den Einstellungen korrigiert.~Auf Forever stehen männliche Gnomen- und Draeneistimmen auf Englisch und Chinesisch für Boss und Klasse separat zur Wahl.~Allgemeine Stärkungswarnungen im Kampf und verspätete Meldungen behoben.~Zielwarnung bei niedriger Gesundheit entfernt, Schwelle und Farbe bleiben erhalten.",
    "Ajout des réglages de couleur et de seuil de vie basse pour la cible en mode minimal.~Correction des aperçus de texture trop hauts dans les réglages.~Sur Forever, ajout de voix masculines de gnome et draeneï en anglais et chinois, sélectionnables séparément pour les boss et les classes.~Correction des alertes vocales de bonus en combat et des annonces tardives.~Suppression de la voix de vie basse de la cible, avec conservation du seuil et de la couleur.",
    "Se añadieron ajustes de color y umbral de salud baja para el objetivo en modo mínimo.~Se corrigieron las vistas previas de textura demasiado altas.~En Forever se añadieron voces masculinas de gnomo y draenei en inglés y chino para jefes y clases, con selección independiente.~Se corrigieron avisos de beneficios en combate y anuncios tardíos.~Se eliminó la voz de salud baja del objetivo y se conservaron el umbral y el color.",
    "Aggiunte impostazioni di colore e soglia per la salute bassa del bersaglio in modalità minima.~Corrette le anteprime delle texture troppo alte.~Su Forever sono disponibili voci maschili di gnomo e draenei in inglese e cinese, selezionabili separatamente per boss e classi.~Corretti gli avvisi dei benefici in combattimento e quelli tardivi.~Rimosso il suono di salute bassa del bersaglio, mantenendo soglia e colore.",
    "Adicionadas configurações de cor e limite de vida baixa para o alvo no modo mínimo.~Corrigidas prévias de textura altas demais nas configurações.~No Forever foram adicionadas vozes masculinas de gnomo e draenei em inglês e chinês, selecionáveis separadamente para chefes e classes.~Corrigidos alertas de benefícios em combate e anúncios atrasados.~Removida a voz de vida baixa do alvo, mantendo limite e cor.",
    "Для минимальной рамки цели добавлены настройки цвета и порога низкого здоровья.~Исправлен слишком высокий предпросмотр текстур в настройках.~На Forever добавлены мужские голоса гнома и дренея на английском и китайском с отдельным выбором для боссов и классов.~Исправлены пропущенные в бою и запоздалые голосовые уведомления об эффектах.~Голосовое предупреждение о низком здоровье цели удалено, порог и цвет сохранены.",
    "최소 모드 대상 프레임에 낮은 생명력 색상과 기준값 설정을 추가했습니다.~설정 창의 진행 바 텍스처 미리보기가 지나치게 높게 표시되던 문제를 수정했습니다.~Forever 우두머리와 직업 알림에 영어와 중국어 노움 및 드레나이 남성 음성을 추가하고 개별 선택을 지원합니다.~전투 중 강화 효과 알림 누락과 전투 종료 후 늦은 재생을 수정했습니다.~대상 낮은 생명력 음성을 제거하고 기준값과 색상은 유지했습니다."
 },"|")},
{1285,"2026/12/25",table.concat({
    "Try the client health calculator for low target health alerts when direct readings are unavailable.",
    "目标血量不可读时，尝试通过客户端生命值计算器判断低血量语音。",
    "目標血量無法讀取時，嘗試透過用戶端生命值計算器判斷低血量語音。",
    "Bei fehlenden Lebenswerten den Lebensrechner für Zielwarnungen versuchen.",
    "Si la vie de la cible est indisponible, essayer le calculateur du client pour les alertes.",
    "Si no se puede leer la salud del objetivo, intentar usar el cálculo del cliente para los avisos.",
    "Se la salute del bersaglio non è disponibile, provare il calcolatore del client per gli avvisi.",
    "Se a vida do alvo não estiver disponível, tentar usar o cálculo do cliente para alertas.",
    "Если здоровье цели недоступно, для предупреждений используется расчёт клиента при наличии данных.",
    "대상 생명력을 읽을 수 없을 때 클라이언트의 생명력 계산기로 경고 조건을 확인합니다."
 },"|")},
{1284,"2026/12/25",table.concat({
    "Target alerts also use readable health threshold results. Recent alert diagnostics survive UI reloads in character saves.",
    "目标低血量语音可使用客户端提供的可读阈值结果，角色存档保留重载前的提示记录。",
    "目標低生命值語音可使用用戶端提供的可讀門檻結果，角色存檔保留重新載入前的提示記錄。",
    "Zielwarnungen nutzen auch lesbare Schwellenwerte. Die letzten Diagnosedaten bleiben beim Neuladen im Charakterprofil erhalten.",
    "Les alertes utilisent aussi le résultat lisible du seuil de vie. Le diagnostic est conservé par personnage après rechargement.",
    "Los avisos usan también el resultado legible del umbral de salud. El diagnóstico se conserva por personaje al recargar.",
    "Gli avvisi usano anche il risultato leggibile della soglia di salute. La diagnostica resta salvata per personaggio dopo la ricarica.",
    "Os alertas também usam o resultado legível do limite de vida. O diagnóstico fica salvo por personagem após recarregar.",
    "Оповещения учитывают доступный результат проверки порога здоровья. Данные диагностики сохраняются для персонажа при перезагрузке.",
    "대상의 생명력 기준 판정 결과를 읽을 수 있으면 알림에 활용합니다. UI를 다시 불러와도 캐릭터별 진단 기록이 유지됩니다."
 },"|")},
{1283,"2026/12/25",table.concat({
    "Target health alerts can use available missing health data. Recent detection and playback results are saved locally.",
    "目标低血量提示可使用已损失生命值判断阈值，并在本地记录最近的检测和播放结果。",
    "目標低血量提示可使用已損失生命值判斷門檻，並在本機記錄最近的偵測和播放結果。",
    "Zielwarnungen können fehlende Gesundheit nutzen. Die letzten Prüfungen und Wiedergabeergebnisse werden lokal gespeichert.",
    "Les alertes de cible peuvent utiliser les points de vie manquants. Les derniers résultats de détection et de lecture sont conservés localement.",
    "Las alertas pueden usar la salud que le falta al objetivo. Los últimos resultados de detección y reproducción se guardan localmente.",
    "Gli avvisi possono usare la salute mancante del bersaglio. Gli ultimi risultati di rilevamento e riproduzione vengono salvati localmente.",
    "Os alertas podem usar a vida perdida do alvo. Os resultados recentes de detecção e reprodução são salvos localmente.",
    "Для оповещения можно использовать недостающее здоровье цели. Последние результаты проверки и воспроизведения сохраняются локально.",
    "대상의 잃은 생명력으로도 알림 기준을 확인하며 최근 감지 및 재생 결과를 로컬에 저장합니다."
 },"|")},
{1282,"2026/12/25",table.concat({
    "Target health alerts now play once per selection when current health is below the threshold, including when you select a target already below it.",
    "目标当前生命值低于阈值时播报，每次选中目标只播一次。选中时已低于阈值也会播报。",
    "目標目前生命值低於門檻時播報，每次選取目標只播一次。選取時已低於門檻也會播報。",
    "Der Hinweis ertönt pro Zielauswahl einmal, sobald die Gesundheit unter dem Schwellenwert liegt, auch wenn sie bereits bei der Auswahl darunter liegt.",
    "Une seule annonce est jouée par sélection lorsque la vie de la cible est sous le seuil, même si elle est déjà basse à la sélection.",
    "El aviso se reproduce una vez por selección si la salud del objetivo está por debajo del umbral, incluso al seleccionarlo.",
    "L’avviso viene riprodotto una volta per selezione se la salute del bersaglio è sotto la soglia, anche al momento della selezione.",
    "O alerta toca uma vez por seleção quando a vida do alvo está abaixo do limite, inclusive se já estiver baixa ao selecioná-lo.",
    "Сигнал звучит один раз за выбор цели, если её здоровье ниже порога, в том числе в момент выбора.",
    "대상의 생명력이 기준보다 낮으면 대상 선택당 한 번만 알립니다. 선택할 때 이미 기준보다 낮아도 알립니다."
 },"|")},
{1281,"2026/12/25",table.concat({
    "Improved target low-health voice alerts in both layouts when a readable health percentage is available.",
    "改进标准和极简模式的目标低血量语音检测，在可读取血量百分比时按阈值播报。",
    "改善標準和極簡模式的目標低血量語音偵測，在可讀取血量百分比時依門檻播報。",
    "Die Sprachwarnung bei niedriger Zielgesundheit nutzt in beiden Layouts den verfügbaren Gesundheitsprozentsatz.",
    "Dans les deux dispositions, l’alerte vocale de vie faible utilise désormais le pourcentage de vie disponible de la cible.",
    "Se ha mejorado el aviso de voz de salud baja del objetivo en ambos diseños cuando se puede leer el porcentaje de salud.",
    "Migliorato l’avviso vocale di salute bassa del bersaglio in entrambi i layout quando la percentuale di salute è accessibile.",
    "Melhorado o aviso de voz de vida baixa do alvo nos dois layouts quando a porcentagem de vida está disponível.",
    "Улучшено голосовое оповещение о низком здоровье цели в обоих режимах, когда доступен процент здоровья.",
    "두 레이아웃에서 대상의 생명력 비율을 읽을 수 있을 때 낮은 생명력 음성 알림이 작동하도록 개선했습니다."
 },"|")},
{1280,"2026/12/25",table.concat({
    "Fixed general buff voice alerts in combat on Forever and prevented delayed announcements after combat.",
    "修复无限服战斗中通用增益语音漏播，避免脱战后补播。",
    "Forever에서 전투 중 일반 강화 효과 음성 알림이 누락되거나 전투 종료 후 뒤늦게 재생되는 문제를 수정했습니다.",
    "修正無限服戰鬥中通用增益語音漏播，避免脫離戰鬥後補播。",
    "Die allgemeinen Sprachhinweise für Stärkungszauber auf Forever werden jetzt im Kampf ausgelöst und nach dem Kampf nicht nachgeholt.",
    "Les alertes vocales d’amélioration sur Forever se déclenchent désormais en combat sans lecture tardive après le combat.",
    "Se han corregido los avisos de voz de beneficios en combate en Forever y se ha evitado su reproducción tardía al salir del combate.",
    "Corretti gli avvisi vocali dei benefici in combattimento su Forever e rimossa la riproduzione tardiva a fine combattimento.",
    "Corrigidos os avisos de voz de benefícios em combate no Forever e evitada a reprodução tardia após o combate.",
    "Исправлены голосовые оповещения о положительных эффектах в бою на Forever. После боя пропущенные оповещения не воспроизводятся." },"|")},
{1279,"2026/12/25",table.concat({
    "Added an English gnome voice for the target low-health alert in both layouts. Chinese interfaces use the Chinese recording.",
    "两种模式的目标低血量提示新增侏儒女声英文版，中文界面播放中文。",
    "兩種模式的目標低血量提示新增地精女聲英文版，中文介面播放中文。",
    "Beide Layouts bieten jetzt eine englische Gnomenstimme bei niedriger Zielgesundheit. Die chinesische Oberfläche verwendet die chinesische Aufnahme.",
    "Les deux dispositions proposent une voix de gnome en anglais pour la vie faible de la cible. L’interface chinoise utilise la version chinoise.",
    "Ambos diseños incluyen una voz de gnoma en inglés para la salud baja del objetivo. La interfaz en chino usa la grabación china.",
    "Entrambi i layout includono una voce di gnoma in inglese per la salute bassa del bersaglio. L’interfaccia cinese usa la registrazione cinese.",
    "Os dois layouts incluem voz de gnoma em inglês para a vida baixa do alvo. A interface em chinês usa a gravação chinesa.",
    "В обоих режимах добавлена английская озвучка низкого здоровья цели голосом гномки. В китайском интерфейсе звучит китайская запись.",
    "두 레이아웃의 대상 저생명력 알림에 영어 노움 여성 음성을 추가했습니다. 중국어 인터페이스에서는 중국어 음성이 재생됩니다."
 },"|")},
{1278,"2026/12/25",table.concat({
    "Minimal mode now supports target low-health colors. Both layouts have an optional execute callout, enabled by default.~Boss frames now show debuffs and the spell name below the cast bar.~Fixed stretched status bar texture previews in settings.",
    "极简模式新增目标低血量变色。两种模式均支持斩杀语音，默认开启。~首领框体新增减益图标，施法条下方显示施法名称。~修复设置窗口进度条材质预览纵向拉伸。",
    "極簡模式新增目標低血量變色。兩種模式均支援斬殺語音，預設開啟。~首領框體新增減益圖示，施法條下方顯示施法名稱。~修正設定視窗進度條材質預覽垂直拉伸。",
    "Der Minimalmodus unterstützt die Farbe für niedrige Zielgesundheit. Beide Layouts haben einen standardmäßig aktiven Sprachhinweis.~Bossrahmen zeigen Schwächungen und den Zaubernamen unter der Zauberleiste.~Verzerrte Texturvorschauen wurden korrigiert.",
    "Le mode minimal permet de colorer la vie faible de la cible. Les deux modes proposent une annonce vocale activée par défaut.~Les cadres de boss affichent les affaiblissements et le nom du sort sous la barre d’incantation.~Correction des aperçus de textures étirés.",
    "El modo mínimo cambia el color con poca salud. Ambos diseños incluyen un aviso de voz activado por defecto.~Los marcos de jefe muestran perjuicios y el nombre del hechizo bajo la barra de lanzamiento.~Se corrigió el estiramiento de las texturas en los ajustes.",
    "La modalità minima supporta il colore di salute bassa. Entrambi i layout offrono un avviso vocale attivo per impostazione predefinita.~I riquadri dei boss mostrano i malus e il nome dell’incantesimo sotto la barra di lancio.~Corrette le anteprime delle texture allungate.",
    "O modo mínimo oferece uma cor para vida baixa do alvo. Os dois layouts têm aviso de voz ativo por padrão.~Os quadros de chefe mostram efeitos negativos e o nome do feitiço sob a barra de lançamento.~Corrigidas as prévias de textura esticadas.",
    "В минимальном режиме добавлен цвет низкого здоровья цели. В обоих режимах по умолчанию включена голосовая подсказка.~Рамки боссов показывают ослабления и название заклинания под полосой применения.~Исправлено растяжение текстур в настройках.",
    "최소 모드에 대상의 낮은 생명력 색상을 추가했습니다. 두 모드 모두 마무리 음성이 기본으로 켜집니다.~우두머리 프레임에 약화 효과와 시전 바 아래 주문 이름을 표시합니다.~설정 창에서 진행 바 텍스처가 늘어나는 문제를 수정했습니다."
 },"|")},
{1277,"2026/12/25",table.concat({
    "Added male gnome and draenei voices in English and Chinese for boss and class alerts on Forever. Choose a voice independently for each module.",
    "无限服首领预警和职业语音新增侏儒男声与德莱尼男声，支持中英文。两个模块可独立选择音色。",
    "無限服首領預警和職業語音新增地精男聲與德萊尼男聲，支援中英文。兩個模組可獨立選擇音色。",
    "Auf Forever gibt es für Boss- und Klassenwarnungen neue männliche Gnomen- und Draeneistimmen auf Englisch und Chinesisch. Die Stimme lässt sich für jedes Modul separat wählen.",
    "Sur Forever, les alertes de boss et de classe proposent des voix masculines de gnome et de draeneï en anglais et en chinois. Chaque module a son propre choix de voix.",
    "En Forever, los avisos de jefe y clase incluyen voces masculinas de gnomo y draenei en inglés y chino. Elige la voz de cada módulo por separado.",
    "Su Forever, gli avvisi dei boss e di classe offrono voci maschili di gnomo e draenei in inglese e cinese. Ogni modulo ha una scelta indipendente.",
    "No Forever, os alertas de chefe e classe ganharam vozes masculinas de gnomo e draenei em inglês e chinês. Escolha a voz de cada módulo separadamente.",
    "На Forever добавлены мужские голоса гнома и дренея на английском и китайском для оповещений о боссах и классовых умениях. Голос выбирается отдельно для каждого модуля.",
    "Forever의 우두머리 및 직업 알림에 영어와 중국어 노움 남성 및 드레나이 남성 음성을 추가했습니다. 모듈별로 음성을 선택할 수 있습니다."
 },"|")},
{1276,"2026/12/25",table.concat({
    "Install MangUI Core and the modules you want. Existing profiles and both layouts are preserved.~The overview lets you switch layouts, unlock movement and enable modules per character. Reload to apply module changes.~The overview shows installed versions and dates. Hover over a scroll for release notes or click to pin them. The core scroll shows the full history.~Redesigned settings with a compact dark layout, updated controls and improved language font support.~Target of target now shows debuffs with adjustable scale, count, rows and offsets.~Fixed truncated target health in Minimal mode and missing or thin boss health bars when health data is restricted.~Forever skill trackers 1 and 2 show effect duration before cooldown and glow only while the effect is active.~Fixed a startup error in raid vulnerability tracking when a saved spell name still needs to be resolved.~Utilities now have a separate add-on for chat buttons, system menus, experience, mouse tools, combat notices and enhanced voices.~Forever adds separate raid alerts for the Barrow Deeps, Hyjal Summit and Onyxia. Configure 120 cues across 23 encounters by boss and role.~Move and scale the glass alert banners. They show spell and action icons, a countdown and up to three concurrent alerts.~English and Chinese boss calls use gnome or blood elf voices, put actions first and prioritize urgent cues.~Expanded DBM support and debuff checks. Shriek warns on cast only, Multi-Shot gives a text-only advance warning and Mournful Blow has two alerts.~Forever adds general and nine-class voice alerts for casts, buffs, cooldowns and victories. Each page and cue can be toggled separately.~Class skills with base cooldowns of at least 30 seconds pair cast and ready alerts. New entries default to enabled. Improved combat cooldown and Crusader detection.~Added the female blood elf voice alongside the female gnome voice for English and Chinese alerts.",
    "安装 MangUI 核心和所需模块，保留已有配置和两套布局。~总览可切换布局、解锁移动和按角色启停模块，模块开关在重载后生效。~总览显示已安装版本和日期。悬浮卷轴查看日志，点击固定。核心卷轴显示完整历史。~设置窗口采用紧凑的深色布局，更新控件样式并改善多语言字体显示。~目标的目标新增减益图标，可调缩放、数量、每行数量和偏移。~修复极简模式目标生命值截断，以及血量受限时首领血条消失或过细的问题。~无限服职业技能监控 1 和 2 优先显示效果持续时间，结束后显示冷却，发光仅在效果生效时出现。~修复团队易伤监控在启动时解析已保存法术名称可能报错的问题。~辅助模块独立安装，包含聊天按钮、系统菜单、经验条、鼠标功能、战斗提示和人声增强。~无限服新增深穴、海加尔峰和奥妮克希亚独立预警，23 场首领战共 120 条提示，可按首领和职责设置。~玻璃提示条可移动和缩放，显示法术、行动图标和倒计时，最多同时显示三条。~首领语音支持中英文侏儒和血精灵女声，先报行动，优先播放紧急提示。~扩展 DBM 识别和减益补查。尖啸仅施放时提醒，多重射击提前预警仅显示文字，悲哀之击分两次提醒。~无限服新增通用和九职业语音，播报施法、增益、冷却就绪和副本胜利。页面和单项可独立开关。~基础冷却至少 30 秒的职业技能按施法和就绪成对排列，新增项目默认开启。改善战斗中冷却和十字军识别。~新增血精灵女声，通用和职业语音可选侏儒或血精灵女声，支持中英文。",
    "安裝 MangUI 核心和所需模組，保留既有設定和兩套版面。~總覽可切換版面、解鎖移動和依角色啟停模組，模組開關在重載後生效。~總覽顯示已安裝版本和日期。將滑鼠移到卷軸上查看日誌，點擊固定。核心卷軸顯示完整歷史。~設定視窗採用緊湊的深色版面，更新控制項樣式並改善多語言字型顯示。~目標的目標新增減益圖示，可調縮放、數量、每列數量和偏移。~修正極簡模式目標生命值截斷，以及血量受限時首領血條消失或過細的問題。~無限服職業技能監控 1 和 2 優先顯示效果持續時間，結束後顯示冷卻，僅在效果生效時發光。~修正團隊易傷監控在啟動時解析已儲存法術名稱可能出錯的問題。~輔助模組可獨立安裝，包含聊天按鈕、系統選單、經驗條、滑鼠功能、戰鬥提示和人聲增強。~無限服新增深穴、海加爾峰和奧妮克希亞獨立預警，23 場首領戰共 120 條提示，可依首領和職責設定。~玻璃提示條可移動和縮放，顯示法術、行動圖示和倒數計時，最多同時顯示三條。~首領語音支援中英文侏儒和血精靈女聲，先報行動，優先播放緊急提示。~擴充 DBM 識別和減益補查。尖嘯僅施放時提醒，多重射擊提前預警僅顯示文字，悲哀之擊分兩次提醒。~無限服新增通用和九職業語音，播報施法、增益、冷卻就緒和副本勝利。頁面和單項可獨立開關。~基礎冷卻至少 30 秒的職業技能依施法和就緒成對排列，新增項目預設開啟。改善戰鬥中冷卻和十字軍識別。~新增血精靈女聲，通用和職業語音可選地精或血精靈女聲，支援中英文。",
    "Installiere den MangUI-Kern und die gewünschten Module. Profile und beide Layouts bleiben erhalten.~In der Übersicht kannst du Layouts wechseln, das Verschieben freigeben und Module pro Charakter aktivieren. Lade die Oberfläche neu.~Die Übersicht zeigt installierte Versionen und Daten. Die Schriftrolle zeigt Hinweise beim Darüberfahren und fixiert sie beim Anklicken. Der Kern zeigt den gesamten Verlauf.~Das Einstellungsfenster hat ein kompaktes dunkles Layout, neue Bedienelemente und bessere Schriftunterstützung.~Das Ziel des Ziels zeigt Schwächungen mit einstellbarer Größe, Anzahl, Zeilen und Position.~Abgeschnittene Zielgesundheit im Minimalmodus und fehlende oder schmale Bossleisten bei eingeschränkten Daten wurden korrigiert.~Die Fertigkeitsanzeigen 1 und 2 auf Forever zeigen erst die Effektdauer, dann die Abklingzeit und leuchten nur während des Effekts.~Ein Startfehler bei der Auflösung gespeicherter Zaubernamen in der Schlachtzugs-Verwundbarkeitsanzeige wurde behoben.~Das eigene Hilfsmodul enthält Chatknöpfe, Systemmenü, Erfahrungsleiste, Mausfunktionen, Kampfhinweise und Stimmen.~Forever bietet 120 getrennte Warnungen für 23 Kämpfe in den Grabhöhlen, auf dem Hyjalgipfel und bei Onyxia. Konfiguration nach Boss und Rolle.~Die verschiebbaren und skalierbaren Banner zeigen Zauber, Aktionen und einen Countdown. Bis zu drei Hinweise erscheinen gleichzeitig.~Englische und chinesische Bossansagen mit Gnomen- oder Blutelfenstimme nennen zuerst die Aktion und priorisieren dringende Hinweise.~Mehr DBM-Meldungen und Schwächungsprüfungen. Schrei warnt beim Wirken, Mehrfachschuss vorab nur per Text und Trauerschlag zweimal.~Forever bietet allgemeine Ansagen und Ansagen für neun Klassen zu Zaubern, Stärkungen, Abklingzeiten und Siegen. Seiten und Hinweise sind einzeln schaltbar.~Klassenfähigkeiten ab 30 Sekunden Grundabklingzeit haben Ansagen für Wirken und Bereitschaft. Neue Einträge sind aktiv. Abklingzeiten und Kreuzfahrer werden im Kampf besser erkannt.~Für englische und chinesische Ansagen steht neben der Gnomenstimme eine Blutelfenstimme zur Wahl.",
    "Installez le cœur de MangUI et les modules souhaités. Les profils et les deux dispositions sont conservés.~La vue d’ensemble permet de changer de disposition, de déverrouiller le déplacement et de gérer les modules par personnage. Rechargez l’interface.~La vue d’ensemble indique les versions installées et leurs dates. Survolez le parchemin pour lire les notes ou cliquez pour les épingler. Le cœur affiche tout l’historique.~Les réglages adoptent une présentation sombre et compacte, de nouveaux contrôles et une meilleure prise en charge des polices.~La cible de la cible affiche les affaiblissements avec taille, nombre, lignes et décalages réglables.~Correction des points de vie tronqués en mode minimal et des barres de boss absentes ou trop fines lorsque les données sont limitées.~Sur Forever, les suivis 1 et 2 affichent la durée de l’effet avant la recharge et brillent seulement pendant l’effet.~Correction d’une erreur au démarrage lors de la résolution des noms de sorts enregistrés dans le suivi des vulnérabilités de raid.~Le module utilitaire regroupe les boutons de discussion, le menu système, l’expérience, la souris, les alertes de combat et les voix.~Forever propose 120 alertes pour 23 combats dans les profondeurs du tertre, au sommet d’Hyjal et chez Onyxia. Réglages par boss et rôle.~Les bandeaux déplaçables et redimensionnables affichent les sorts, les actions et un compte à rebours. Trois alertes peuvent apparaître à la fois.~Les annonces en anglais et en chinois utilisent une voix de gnome ou d’elfe de sang. L’action et les alertes urgentes sont prioritaires.~Prise en charge étendue de DBM et des affaiblissements. Cri alerte à l’incantation, Tir multiple prévient par texte et Coup funeste a deux alertes.~Forever ajoute des annonces générales et pour neuf classes, avec sorts, améliorations, recharges et victoires. Chaque page et alerte se règle séparément.~Les compétences à recharge de base d’au moins 30 secondes ont deux annonces. Les nouvelles entrées sont activées. Détection améliorée des recharges et de Croisé en combat.~Les alertes en anglais et en chinois proposent désormais une voix d’elfe de sang en plus de la voix de gnome.",
    "Instala el núcleo de MangUI y los módulos que quieras. Se conservan los perfiles y ambos diseños.~En la vista general puedes cambiar el diseño, desbloquear el movimiento y activar módulos por personaje. Recarga la interfaz para aplicar los cambios.~La vista general muestra versiones y fechas. Pasa el cursor por el pergamino para ver las notas o haz clic para fijarlas. El núcleo muestra todo el historial.~Los ajustes tienen un diseño oscuro y compacto, controles renovados y mejor compatibilidad con las fuentes.~El objetivo del objetivo muestra perjuicios con tamaño, cantidad, filas y posición ajustables.~Se corrigieron la salud recortada en modo mínimo y las barras de jefe ausentes o muy finas con datos restringidos.~En Forever, los seguimientos 1 y 2 muestran primero la duración y luego la reutilización. Solo brillan durante el efecto.~Se corrigió un error al iniciar el seguimiento de vulnerabilidades de banda con nombres de hechizos guardados.~El módulo de utilidades incluye botones de chat, menú del sistema, experiencia, ratón, avisos de combate y voces.~Forever incluye 120 avisos para 23 encuentros en las profundidades del túmulo, la cima de Hyjal y Onyxia. Configuración por jefe y función.~Los avisos se pueden mover y escalar. Muestran hechizos, acciones y cuenta atrás, con hasta tres avisos simultáneos.~Las voces de gnoma o elfa de sangre en inglés y chino indican primero la acción y priorizan los avisos urgentes.~Más avisos de DBM y comprobaciones de perjuicios. Chillido avisa al lanzar, Disparo múltiple anticipa solo por texto y Golpe lúgubre tiene dos avisos.~Forever añade voces generales y para nueve clases con lanzamientos, beneficios, reutilizaciones y victorias. Cada página y aviso se activa por separado.~Las habilidades con reutilización base de al menos 30 segundos tienen avisos de lanzamiento y disponibilidad. Las nuevas entradas están activas. Mejor detección de Cruzado y reutilizaciones en combate.~Los avisos en inglés y chino permiten elegir entre las voces de gnoma y elfa de sangre.",
    "Installa il nucleo di MangUI e i moduli desiderati. Profili e due layout vengono conservati.~La panoramica consente di cambiare layout, sbloccare lo spostamento e attivare moduli per personaggio. Ricarica l’interfaccia.~La panoramica mostra versioni e date. Passa sulla pergamena per leggere le note o fai clic per fissarle. Il nucleo mostra tutta la cronologia.~Le impostazioni hanno un layout scuro e compatto, nuovi controlli e una migliore gestione dei caratteri.~Il bersaglio del bersaglio mostra i malus con scala, quantità, righe e posizione regolabili.~Corretti i valori troncati in modalità minima e le barre dei boss assenti o sottili con dati limitati.~Su Forever, i monitor 1 e 2 mostrano prima la durata e poi il recupero. Si illuminano solo durante l’effetto.~Corretto un errore all’avvio durante la risoluzione dei nomi degli incantesimi salvati nel monitoraggio delle vulnerabilità del gruppo d’incursione.~Il modulo utilità include pulsanti chat, menu di sistema, esperienza, mouse, avvisi di combattimento e voci.~Forever offre 120 avvisi per 23 scontri nelle profondità del tumulo, sulla vetta di Hyjal e da Onyxia. Impostazioni per boss e ruolo.~I banner mobili e scalabili mostrano incantesimi, azioni e conto alla rovescia. Fino a tre avvisi contemporanei.~Le voci di gnoma o elfa del sangue in inglese e cinese indicano prima l’azione e danno precedenza agli avvisi urgenti.~Più avvisi DBM e controlli dei malus. Stridio avvisa al lancio, Tiro multiplo anticipa solo con testo e Colpo funesto ha due avvisi.~Forever aggiunge avvisi generali e per nove classi su lanci, benefici, recuperi e vittorie. Pagine e avvisi sono indipendenti.~Le abilità con recupero base di almeno 30 secondi hanno avvisi di lancio e disponibilità. Le nuove voci sono attive. Migliorato il rilevamento di Crociato e recuperi in combattimento.~Gli avvisi in inglese e cinese offrono le voci di gnoma ed elfa del sangue.",
    "Instale o núcleo do MangUI e os módulos desejados. Os perfis e os dois layouts são preservados.~Na visão geral, altere layouts, desbloqueie a movimentação e ative módulos por personagem. Recarregue a interface para aplicar as alterações.~A visão geral mostra versões e datas. Passe o cursor sobre o pergaminho para ler as notas ou clique para fixá-las. O núcleo mostra todo o histórico.~As configurações têm layout escuro e compacto, controles renovados e melhor suporte a fontes.~O alvo do alvo mostra efeitos negativos com escala, quantidade, linhas e posição ajustáveis.~Corrigida a vida truncada no modo mínimo e as barras de chefe ausentes ou finas com dados restritos.~No Forever, os monitores 1 e 2 mostram a duração antes da recarga e brilham apenas durante o efeito.~Corrigido um erro ao iniciar o monitoramento de vulnerabilidades de raide com nomes de feitiços salvos.~O módulo de utilitários reúne botões de chat, menu do sistema, experiência, mouse, alertas de combate e vozes.~Forever oferece 120 alertas para 23 encontros nas profundezas do túmulo, no Monte Hyjal e em Onyxia. Ajustes por chefe e função.~Os avisos móveis e redimensionáveis mostram feitiços, ações e contagem regressiva. Até três alertas simultâneos.~Vozes de gnoma ou elfa sangrenta em inglês e chinês indicam primeiro a ação e priorizam alertas urgentes.~Mais avisos do DBM e verificações de efeitos negativos. Guincho avisa ao lançar, Tiro Múltiplo antecipa só por texto e Golpe Lúgubre tem dois avisos.~Forever adiciona vozes gerais e de nove classes para lançamentos, benefícios, recargas e vitórias. Páginas e avisos são independentes.~Habilidades com recarga base de pelo menos 30 segundos têm avisos de uso e disponibilidade. Novos itens vêm ativos. Melhor detecção de Cruzado e recargas em combate.~Os avisos em inglês e chinês oferecem as vozes de gnoma e elfa sangrenta.",
    "Установите ядро MangUI и нужные модули. Профили и оба варианта расположения сохраняются.~В обзоре можно менять расположение, разблокировать перемещение и включать модули для каждого персонажа. Перезагрузите интерфейс.~В обзоре показаны версии и даты. Наведите курсор на свиток для просмотра изменений или нажмите для закрепления. В ядре доступна вся история.~Обновлены тёмное оформление настроек, элементы управления и поддержка шрифтов.~Для цели цели добавлены ослабления с настройкой масштаба, количества, рядов и смещения.~Исправлены обрезанные значения здоровья в минимальном режиме и исчезающие или тонкие полосы боссов.~На Forever индикаторы 1 и 2 показывают сначала длительность эффекта, потом восстановление. Свечение активно только во время эффекта.~Исправлена ошибка при запуске отслеживания уязвимостей рейда с сохранёнными названиями заклинаний.~Отдельный модуль включает кнопки чата, системное меню, опыт, функции мыши, боевые уведомления и озвучку.~На Forever доступны 120 оповещений для 23 боёв в глубинах кургана, на вершине Хиджала и у Ониксии. Настройки по боссу и роли.~Перемещаемые панели с настройкой масштаба показывают заклинания, действия и отсчёт. Одновременно до трёх предупреждений.~Голоса гномки и эльфийки крови на английском и китайском сначала называют действие. Срочные предупреждения имеют приоритет.~Расширена поддержка DBM и проверка ослаблений. Визг отмечается при применении, Залп заранее только текстом, Скорбный удар дважды.~На Forever добавлены общие и классовые голоса для девяти классов, заклинаний, усилений, восстановления и побед. Страницы и сигналы включаются отдельно.~Для умений с восстановлением от 30 секунд добавлены парные сигналы применения и готовности. Новые пункты включены. Улучшено отслеживание восстановления и Рыцаря в бою.~Для английских и китайских оповещений добавлен женский голос эльфийки крови.",
    "MangUI 코어와 원하는 모듈을 설치하세요. 기존 프로필과 두 레이아웃이 유지됩니다.~개요에서 레이아웃 전환, 이동 잠금 해제, 캐릭터별 모듈 설정이 가능합니다. 모듈 변경은 UI를 다시 불러오면 적용됩니다.~개요에 설치 버전과 날짜가 표시됩니다. 두루마리에 마우스를 올려 내역을 보고 클릭해 고정하세요. 코어에서 전체 내역을 볼 수 있습니다.~설정 창을 간결한 어두운 레이아웃으로 바꾸고 조작 요소와 다국어 글꼴 표시를 개선했습니다.~대상의 대상에 약화 효과를 표시하고 크기, 개수, 행 및 위치를 조절할 수 있습니다.~최소 모드에서 대상 생명력이 잘리거나 제한된 정보로 우두머리 생명력 바가 사라지고 얇아지던 문제를 수정했습니다.~Forever 기술 추적 1과 2는 효과 지속 시간을 먼저 표시하고 종료 후 재사용 대기시간을 표시합니다. 효과가 유지될 때만 빛납니다.~공격대 취약점 추적이 시작될 때 저장된 주문 이름을 확인하는 과정에서 발생하던 오류를 수정했습니다.~보조 모듈에 채팅 버튼, 시스템 메뉴, 경험치 바, 마우스 기능, 전투 알림, 음성 효과가 포함됩니다.~Forever의 고분 심층, 하이잘 정상, 오닉시아 전투 23개에 알림 120개가 추가되었습니다. 우두머리와 역할별 설정이 가능합니다.~알림 배너를 이동하고 크기를 조정할 수 있습니다. 주문, 행동 아이콘과 카운트다운을 최대 세 줄까지 표시합니다.~영어 및 중국어 노움과 블러드 엘프 음성으로 행동을 먼저 안내하며 긴급 알림을 우선합니다.~DBM 및 약화 효과 확인을 개선했습니다. 비명은 시전 시에만, 일제 사격은 사전 문자로만, 비탄의 일격은 두 번 알립니다.~Forever에 공통 및 9개 직업 음성 알림을 추가했습니다. 시전, 강화 효과, 재사용 대기시간과 승리를 페이지별, 항목별로 설정할 수 있습니다.~기본 재사용 대기시간이 30초 이상인 기술은 시전과 준비 알림이 한 쌍이며 새 항목은 기본 활성화됩니다. 전투 중 재사용 대기시간과 성전사 감지를 개선했습니다.~영어와 중국어 알림에 노움 여성 음성 외에 블러드 엘프 여성 음성을 추가했습니다."
 },"|")},
{1213,"2026/12/19",table.concat({
    "Fixed boss frame recognition for raid bosses on Forever and other clients.~Raid Vulnerability Tracking can require a minimum stack count. Missing or insufficient effects show a reminder, and any configured alternative reaching the threshold hides it. Improved combat handling on Forever.~Mouse-wheel zoom is available on preview canvases and resets when settings close. Main-frame previews have more room on the right.~Party leaders can use role check, ready check and pull countdown. The minimum countdown is 3 seconds.~Prayer of Mending can pass the priest filter in party frames on Forever.~Fixed a Blizzard frame display error and a Boss Timeline preview error.",
    "修复无限服等客户端选中团队副本首领时首领框体可能不显示的问题。~团队易伤监控支持设置最低层数，法术缺失或层数不足时提醒，任一备选法术达到层数后隐藏图标，并改进无限服战斗中的判断。~预览画布支持鼠标滚轮缩放，关闭设置窗口后恢复默认。玩家与目标主框体预览右侧空间增加。~小队队长可使用职责确认、就位确认和开怪倒计时，倒计时最短为 3 秒。~无限服队伍框体的牧师来源筛选支持跳转后的愈合祷言。~修复暴雪框体显示报错和首领预警预览报错。",
    "修復無限服等客戶端選中團隊副本首領時首領框體可能不顯示的問題。~團隊易傷監控支援設定最低層數，法術缺失或層數不足時提醒，任一備選法術達標後隱藏圖示，並改善無限服戰鬥判斷。~預覽畫布支援滑鼠滾輪縮放，關閉設定後還原，主框體預覽右側空間增加。~隊長可使用職責確認、就位確認與開怪倒數，最短 3 秒。~無限服隊伍框體的牧師來源篩選支援跳轉後的癒合禱言。~修復暴雪框體顯示與首領預警預覽錯誤。",
    "Die Erkennung von Schlachtzugsbossen für das Bossfenster wurde verbessert.~Die Schwächenüberwachung unterstützt eine Mindestanzahl an Stapeln und verbessert die Kampferkennung auf Forever.~Vorschauen lassen sich per Mausrad zoomen und werden beim Schließen zurückgesetzt. Die Hauptfenstervorschau bietet rechts mehr Platz.~Gruppenleiter können Rollenprüfung, Bereitschaftsprüfung und Pull-Countdown nutzen. Das Minimum beträgt 3 Sekunden.~Auf Forever berücksichtigt der Priesterfilter das weitergesprungene Gebet der Besserung.~Fehler bei Blizzard-Fenstern und der Boss-Zeitleistenvorschau wurden behoben.",
    "La détection des boss de raid par le cadre de boss a été corrigée.~Le suivi de vulnérabilité accepte un nombre minimal de charges et améliore la détection en combat sur Forever.~Les aperçus se zooment à la molette et se réinitialisent à la fermeture. L’aperçu principal offre plus d’espace à droite.~Les chefs de groupe disposent des vérifications de rôle et de présence et du compte à rebours, avec un minimum de 3 secondes.~Sur Forever, le filtre du prêtre reconnaît la Prière de guérison après son transfert.~Correction d’erreurs des cadres Blizzard et de l’aperçu de la chronologie des boss.",
    "Se corrigió la detección de jefes de banda en el marco de jefe.~El seguimiento de vulnerabilidad admite un mínimo de acumulaciones y mejora la detección en combate en Forever.~Las vistas previas admiten zoom con la rueda y se restablecen al cerrar. La vista principal deja más espacio a la derecha.~Los líderes de grupo pueden usar comprobaciones de función y de preparación y cuenta atrás, con un mínimo de 3 segundos.~En Forever, el filtro de sacerdote reconoce el Rezo de alivio tras saltar.~Se corrigieron errores de los marcos de Blizzard y de la vista previa de la línea temporal.",
    "Corretta l’identificazione dei boss d’incursione nel relativo riquadro.~Il monitoraggio delle vulnerabilità supporta una soglia minima di accumuli e migliora il rilevamento in combattimento su Forever.~Le anteprime supportano lo zoom con la rotellina e si ripristinano alla chiusura. L’anteprima principale ha più spazio a destra.~I capigruppo possono usare controlli dei ruoli e di prontezza e conto alla rovescia, minimo 3 secondi.~Su Forever il filtro sacerdote riconosce Preghiera di Cura dopo il trasferimento.~Corretti errori dei riquadri Blizzard e dell’anteprima della sequenza dei boss.",
    "Corrigida a identificação de chefes de raide no quadro de chefe.~O monitor de vulnerabilidades aceita um mínimo de acúmulos e melhora a detecção em combate no Forever.~As prévias aceitam zoom pela roda do mouse e são restauradas ao fechar. A prévia principal tem mais espaço à direita.~Líderes de grupo podem usar verificações de função e prontidão e contagem regressiva, com mínimo de 3 segundos.~No Forever, o filtro de sacerdote reconhece a Prece de Recomposição após saltar.~Corrigidos erros nos quadros da Blizzard e na prévia da linha do tempo de chefes.",
    "Исправлено определение рейдовых боссов для рамки босса.~Отслеживание уязвимостей поддерживает минимальное число зарядов и улучшает работу в бою на Forever.~Масштаб предпросмотра меняется колесом мыши и сбрасывается при закрытии. Справа в основной рамке больше места.~Лидеры группы могут запускать проверку ролей, готовности и отсчёт от 3 секунд.~На Forever фильтр жреца учитывает переходящий Молитву восстановления.~Исправлены ошибки рамок Blizzard и предпросмотра шкалы босса.",
    "공격대 우두머리 프레임 인식을 수정했습니다.~공격대 취약점 추적에 최소 중첩 수를 설정할 수 있으며 Forever 전투 중 판정을 개선했습니다.~미리보기에서 마우스 휠 확대를 지원하고 창을 닫으면 초기화합니다. 기본 프레임 미리보기 오른쪽 공간을 늘렸습니다.~파티장이 역할 확인, 전투 준비 확인과 3초 이상 전투 시작 카운트다운을 사용할 수 있습니다.~Forever 파티 프레임의 사제 필터가 이동한 회복의 기원을 인식합니다.~블리자드 프레임 표시와 우두머리 시간표 미리보기 오류를 수정했습니다.",
 },"|")},
{1198,"2026/12/15",table.concat({
    "Party frames show current health and health percentage to the left of each member, with separate controls enabled by default. Role icons appear above the member numbers.~Added separate party Buff and Debuff icon scales from 0.5 to 1.5. Buffs scale from the bottom-left corner and Debuffs from the left center.",
    "队伍框体在每个成员左侧显示生命值和生命百分比，提供默认勾选的独立开关。职责图标显示在成员编号上方。~新增队伍 Buff 和 DeBuff 图标独立缩放，范围为 0.5 至 1.5 倍。Buff 固定左下角，DeBuff 固定左侧中点。",
    "隊伍框體在每個成員左側顯示生命值與生命百分比，提供預設勾選的獨立開關。職責圖示顯示在成員編號上方。~新增隊伍 Buff 和 DeBuff 圖示獨立縮放，範圍為 0.5 至 1.5 倍。Buff 固定左下角，DeBuff 固定左側中點。",
    "Gruppenfenster zeigen links neben jedem Mitglied Lebenspunkte und Lebensprozente mit separaten, standardmäßig aktivierten Schaltern. Rollensymbole stehen über den Mitgliedsnummern.~Buff- und Debuffsymbole lassen sich separat von 0,5 bis 1,5 skalieren. Buffs behalten die linke untere Ecke, Debuffs die linke Mitte als Anker.",
    "Les cadres de groupe affichent les points de vie et leur pourcentage à gauche de chaque membre, avec deux options activées par défaut. Les icônes de rôle apparaissent au-dessus des numéros.~Les icônes de buffs et débuffs peuvent être redimensionnées séparément de 0,5 à 1,5. Les buffs gardent leur coin inférieur gauche et les débuffs le milieu du bord gauche.",
    "Los marcos de grupo muestran la salud y su porcentaje a la izquierda de cada miembro, con opciones independientes activadas por defecto. Los iconos de rol aparecen sobre los números.~Las escalas de beneficios y perjuicios se ajustan por separado entre 0,5 y 1,5. Los beneficios fijan la esquina inferior izquierda y los perjuicios el centro del borde izquierdo.",
    "I riquadri del gruppo mostrano salute e percentuale a sinistra di ogni membro, con opzioni indipendenti attive per impostazione predefinita. Le icone dei ruoli sono sopra i numeri.~Le icone di benefici e penalità si ridimensionano separatamente da 0,5 a 1,5. I benefici mantengono fisso l’angolo inferiore sinistro e le penalità il centro del bordo sinistro.",
    "Os quadros de grupo mostram vida e porcentagem à esquerda de cada integrante, com opções independentes ativadas por padrão. Os ícones de função ficam acima dos números.~As escalas dos ícones de bônus e penalidades podem ser ajustadas separadamente de 0,5 a 1,5. Bônus mantêm fixo o canto inferior esquerdo e penalidades o centro da borda esquerda.",
    "Рамки группы показывают здоровье и его процент слева от каждого участника. Оба параметра включены по умолчанию. Значки ролей расположены над номерами.~Размер значков усилений и ослаблений настраивается отдельно от 0,5 до 1,5. Усиления масштабируются от нижнего левого угла, ослабления — от середины левого края.",
    "파티 프레임의 각 구성원 왼쪽에 생명력과 생명력 백분율을 표시하며 두 옵션은 기본으로 켜져 있습니다. 역할 아이콘은 구성원 번호 위에 표시됩니다.~강화 및 약화 효과 아이콘 크기를 각각 0.5에서 1.5까지 조절할 수 있습니다. 강화 효과는 왼쪽 아래, 약화 효과는 왼쪽 중앙을 기준으로 크기가 조절됩니다.",
 },"|")},
{1193,"2026/12/15",table.concat({
    "Raid Vulnerability Tracking supports multiple alternative spells per icon, with existing configurations retained.~Missing Buff Tracking updates reminders in and out of combat, including when a matching buff is gained.~Boss Timeline is available on all clients, supports DBM timers, Masque, scaling, reversed labels and highlight colors. It moves independently when unlocked.~Forever and Titan player cast bars show colored channel ticks with sounds. On Forever, pushback preserves the initial predicted tick timing and removes unreachable tail segments.",
    "团队易伤监控支持为每个图标添加多个备选法术，兼容已有配置。~Buff 缺失监控在战斗内外更新提醒，获得匹配 Buff 后隐藏对应图标。~首领预警监控支持全部客户端、DBM 计时、Masque、缩放、文字反向和高亮颜色，解锁后独立移动。~无限服和时光服玩家施法条支持彩色引导分段及音效。无限服受伤退条后保留起手时预测的跳点节奏，并移除无法到达的尾段。",
    "團隊易傷監控支援為每個圖示加入多個備選法術，並保留既有設定。~Buff 缺失監控在戰鬥內外更新提醒，獲得匹配 Buff 後隱藏對應圖示。~首領預警監控支援所有客戶端、DBM 計時、Masque、縮放、文字反向及高亮顏色，解鎖後獨立移動。~無限服和時光服玩家施法條支援彩色引導分段及音效。無限服受傷退條後保留起手時預測的跳點節奏，並移除無法到達的尾段。",
    "Die Schlachtzugsschwächen-Überwachung unterstützt mehrere alternative Zauber pro Symbol und erhält vorhandene Einstellungen.~Die Überwachung fehlender Buffs aktualisiert Hinweise im und außerhalb des Kampfes und verbirgt sie bei vorhandenem Buff.~Die Boss-Zeitleiste unterstützt alle Clients, DBM-Timer, Masque, Skalierung, umgekehrte Beschriftungen und Hervorhebungsfarben und lässt sich unabhängig verschieben.~Auf Forever und Titan zeigen Spielerzauberleisten farbige Kanalisierungsabschnitte mit Ton. Auf Forever bleiben bei Rückstoß die ursprünglich vorhergesagten Tickzeiten erhalten und unerreichbare Endabschnitte entfallen。",
    "Le suivi de vulnérabilité du raid accepte plusieurs sorts alternatifs par icône et conserve les réglages existants.~Le suivi des buffs manquants actualise les alertes en combat et hors combat et les masque dès qu’un buff correspondant est obtenu.~La chronologie des boss prend en charge tous les clients, les minuteurs DBM, Masque, l’échelle, l’inversion des textes et la couleur de surbrillance. Elle se déplace indépendamment.~Sur Forever et Titan, la barre du joueur affiche les segments colorés de canalisation et leurs sons. Sur Forever, le recul conserve le rythme initial estimé et retire les segments finaux inaccessibles.",
    "El seguimiento de vulnerabilidad de banda admite varios hechizos alternativos por icono y conserva la configuración existente.~El seguimiento de beneficios ausentes actualiza los avisos dentro y fuera de combate y los oculta al obtener un beneficio coincidente.~La línea temporal de jefes admite todos los clientes, temporizadores de DBM, Masque, escala, inversión del texto y color de resalte, y se mueve de forma independiente.~En Forever y Titan, la barra del jugador muestra segmentos de canalización de colores con sonido. En Forever, el retroceso conserva el ritmo inicial estimado y elimina los segmentos finales inalcanzables.",
    "Il monitoraggio delle vulnerabilità dell’incursione supporta più incantesimi alternativi per icona e conserva le impostazioni esistenti.~Il monitoraggio dei buff mancanti aggiorna gli avvisi dentro e fuori dal combattimento e li nasconde quando il buff corrispondente è presente.~La sequenza temporale dei boss supporta tutti i client, timer DBM, Masque, scala, testo invertito e colore di evidenziazione, con spostamento indipendente.~Su Forever e Titan la barra del giocatore mostra segmenti di canalizzazione colorati con suoni. Su Forever il ritardo mantiene il ritmo iniziale previsto ed elimina i segmenti finali irraggiungibili.",
    "O monitoramento de vulnerabilidade da raide aceita várias magias alternativas por ícone e mantém as configurações existentes.~O monitoramento de buffs ausentes atualiza os avisos dentro e fora de combate e os oculta ao obter um buff correspondente.~A linha do tempo de chefes funciona em todos os clientes e oferece temporizadores DBM, Masque, escala, texto invertido e cor de destaque, com movimentação independente.~No Forever e no Titan, a barra do jogador exibe segmentos coloridos de canalização com sons. No Forever, o recuo mantém o ritmo inicial previsto e remove segmentos finais inalcançáveis.",
    "Отслеживание уязвимостей рейда поддерживает несколько альтернативных заклинаний на значок и сохраняет прежние настройки.~Отслеживание отсутствующих эффектов обновляет предупреждения в бою и вне его и скрывает их при получении эффекта.~Шкала предупреждений босса доступна на всех клиентах и поддерживает таймеры DBM, Masque, масштаб, обратное расположение текста и цвет подсветки. Её можно перемещать отдельно.~На Forever и Titan полоса применения показывает цветные интервалы поддерживаемых заклинаний со звуком. На Forever задержка сохраняет исходный прогноз интервалов и убирает недостижимые последние сегменты.",
    "공격대 취약 효과 추적에서 아이콘마다 여러 대체 주문을 추가할 수 있으며 기존 설정이 유지됩니다.~버프 누락 추적이 전투 안팎에서 갱신되고 일치하는 버프를 얻으면 알림이 숨겨집니다.~우두머리 타임라인은 모든 클라이언트, DBM 타이머, Masque, 크기 조절, 글자 반전 및 강조 색상을 지원하며 독립적으로 이동합니다.~Forever와 Titan의 플레이어 시전 바에 색상별 정신 집중 구간과 소리가 표시됩니다. Forever에서 피해로 시전이 밀리면 처음 예측한 간격을 유지하고 도달할 수 없는 마지막 구간을 제거합니다.",
 },"|")},
{1175,"2026/12/09",table.concat({
    "On Retail and Forever, unit frames now use Blizzard’s native Ping template to handle unit pings. A fallback guards against errors when unit identifiers are restricted.",
    "正式服和无限服的单位框体改用暴雪原生信标模板处理单位信标，旧接口在单位标识受限时提供报错保护。",
    "正式服和無限服的單位框體改用暴雪原生信標範本處理單位信標，舊介面在單位識別受限時提供錯誤保護。",
    "Auf Retail und Forever verwenden Einheitenfenster Blizzards native Ping-Vorlage. Ein Fallback schützt bei eingeschränkten Einheitenkennungen vor Fehlern.",
    "Sur Retail et Forever, les cadres d’unité utilisent le modèle natif de signalement de Blizzard. Une solution de repli évite les erreurs lorsque les identifiants sont restreints.",
    "En Retail y Forever, los marcos de unidad usan la plantilla de señales nativa de Blizzard. Una alternativa evita errores cuando los identificadores están restringidos.",
    "Su Retail e Forever, i riquadri unità usano il modello nativo di segnalazione Blizzard. Un ripiego previene errori con identificatori limitati.",
    "No Retail e Forever, os quadros de unidade usam o modelo nativo de sinalização da Blizzard. Uma alternativa evita erros quando os identificadores são restritos.",
    "На Retail и Forever рамки существ используют штатный шаблон сигналов Blizzard. Резервный вариант предотвращает ошибки при ограниченных идентификаторах.",
    "Retail과 Forever의 유닛 프레임이 블리자드의 기본 신호 템플릿을 사용합니다. 유닛 식별자가 제한될 때 오류를 방지하는 대체 처리가 제공됩니다.",
 },"|")},
{1173,"2026/12/08",table.concat({
    "On Forever, Class Skill Tracking 1 and 2 can display player buffs and debuffs in combat, with a cast-duration fallback for Death Wish when its aura is restricted.~Fixed the standard third resource bar’s glow extending outside its frame.~Common Item Tracking and Missing Buff Tracking now save icons and display settings per character and talent profile. Existing settings seed new profiles, and class loading was removed from icon details.~On Retail and Forever, unit frames in standard and minimal modes support the native Ping shortcut.",
    "无限服职业技能监控 1、2 改进战斗中玩家 Buff 和 Debuff 的显示，死亡之愿的光环受限时使用施放记录和持续时间。~修复标准模式第三资源条的高光露出边框。~常用物品监控和 Buff 缺失监控按角色及天赋保存图标和显示设置。已有配置作为新天赋的初始副本，图标详情移除职业加载。~正式服和无限服的标准与极简单位框体支持原生信标快捷键。",
    "無限服職業技能監控 1、2 改善戰鬥中玩家 Buff 和 Debuff 的顯示；死亡之願光環受限時使用施放紀錄與持續時間。~修正標準模式第三資源條高光露出邊框。~常用物品監控和 Buff 缺失監控依角色及天賦保存圖示與顯示設定，既有配置作為新天賦的初始副本，圖示詳情移除職業載入。~正式服和無限服的標準及極簡單位框體支援原生信標快捷鍵。",
    "Auf Forever zeigen Klassenfertigkeiten 1 und 2 Spieler-Buffs und Debuffs im Kampf verbessert an; bei eingeschränkter Todeswunsch-Aura werden Zauberprotokoll und Dauer verwendet.~Der Glanz der dritten Ressourcenleiste bleibt im Rahmen.~Gegenstands- und fehlende Buff-Überwachung speichern Symbole und Anzeige pro Charakter und Talentkonfiguration. Bestehende Einstellungen dienen als Vorlage, die Klassenauswahl wurde entfernt.~Auf Retail und Forever unterstützen Einheitenfenster in beiden Modi die native Ping-Taste。",
    "Sur Forever, les suivis de compétences 1 et 2 affichent mieux les buffs et débuffs du joueur en combat, avec un suivi de durée après lancement pour Souhait mortel si son aura est restreinte.~Correction du débordement de la lueur de la troisième barre de ressource.~Les suivis d’objets et de buffs manquants enregistrent icônes et affichage par personnage et configuration de talents. Les réglages existants servent de modèle et le filtre de classe est retiré.~Sur Retail et Forever, les cadres d’unité des deux modes prennent en charge le raccourci de signalement natif.",
    "En Forever, los seguimientos de clase 1 y 2 mejoran la visualización de beneficios y perjuicios del jugador en combate, con seguimiento de duración tras lanzar Deseo de muerte si su aura está restringida.~Se corrigió el brillo de la tercera barra de recursos fuera del marco.~Los seguimientos de objetos y beneficios ausentes guardan iconos y ajustes por personaje y configuración de talentos. Los ajustes existentes sirven de base y se eliminó el filtro de clase.~En Retail y Forever, los marcos de unidad de ambos modos admiten el atajo de señales nativo.",
    "Su Forever, i monitoraggi abilità 1 e 2 migliorano la visualizzazione di benefici e penalità del giocatore in combattimento, usando la durata dopo il lancio di Desiderio di Morte se l’aura è limitata.~Corretta la luce della terza barra risorse fuori dalla cornice.~I monitoraggi oggetti e benefici mancanti salvano icone e impostazioni per personaggio e configurazione talenti. Le impostazioni esistenti sono il modello iniziale e il filtro classe è stato rimosso.~Su Retail e Forever, i riquadri unità di entrambe le modalità supportano il comando segnale nativo.",
    "No Forever, os monitores de habilidades 1 e 2 melhoram a exibição de benefícios e penalidades do jogador em combate, usando a duração após lançar Desejo da Morte quando a aura é restrita.~Corrigido o brilho da terceira barra de recurso fora da moldura.~Os monitores de itens e benefícios ausentes salvam ícones e ajustes por personagem e configuração de talentos. As configurações existentes servem de modelo e o filtro de classe foi removido.~No Retail e Forever, os quadros de unidade dos dois modos aceitam o atalho de sinalização nativo.",
    "На Forever отслеживание умений 1 и 2 улучшено для эффектов игрока в бою; при ограничении ауры «Жажда смерти» используются событие применения и длительность.~Исправлено свечение третьей полосы ресурса за рамкой.~Отслеживание предметов и отсутствующих эффектов сохраняет значки и настройки для каждого персонажа и набора талантов. Существующие настройки служат шаблоном, выбор класса удалён.~На Retail и Forever рамки существ в обоих режимах поддерживают штатную команду сигнала.",
    "Forever의 직업 기술 추적 1과 2에서 전투 중 플레이어 강화 및 약화 효과 표시를 개선했습니다. 죽음의 소원 오라가 제한되면 시전 기록과 지속시간을 사용합니다.~기본 모드에서 세 번째 자원 막대의 빛이 테두리 밖으로 나오는 문제를 수정했습니다.~자주 쓰는 아이템 및 강화 효과 누락 추적의 아이콘과 표시 설정을 캐릭터와 특성 구성별로 저장합니다. 기존 설정은 새 특성의 초기값이 되며 직업 불러오기 선택은 제거됩니다.~Retail과 Forever의 두 모드 유닛 프레임에서 기본 신호 단축키를 지원합니다.",
 },"|")},
{1168,"2026/12/04",table.concat({
    "Class Skill Tracking 1 and 2 can export and import individual custom-code icons, including code, events, refresh interval, sound and icon settings.~Fixed restricted icon tooltip errors on Forever.~Threat Tracking’s instance-only option now includes all dungeons and raids, including Blackrock Spire.~On Forever, distance tracking in dungeons and raids supports player and monster targets in and out of combat. It uses available spell, action-bar and item ranges for estimates, shows a proven lower bound such as ＞10 when no upper bound is available, and shows — when no reliable data is available.~On Forever, CDM-imported Unsealed Wrath tracks all six Seal Echoes on one icon with the matching artwork and 1–3 stacks. Individual echo icons match their own buff IDs to prevent duplicate triggers.~Improved trigger-only visibility for native auras, linked effects and cooldowns during combat.",
    "职业技能监控 1、2 的自定义代码图标支持单独导出和导入，包含代码、事件、刷新间隔、声音和图标设置。~修复无限服技能图标悬浮提示因锚点受限而报错。~仇恨监控的「仅在副本中显示」涵盖所有地下城和团队副本，包括黑石塔。~无限服地下城和团队副本中的距离监控支持战斗内外的玩家和怪物目标。可使用法术、动作条和物品射程估算距离，只有可靠下限时显示如「＞10」，无可靠数据时显示「—」。~无限服从暴雪 CDM 导入的「解封之怒」在一个图标上跟随六种圣印回响，切换对应图标并显示 1～3 层。手动回响图标按各自 Buff ID 匹配，避免重复触发。~改进原生光环、关联效果和冷却在战斗中「仅触发时显示」的处理。",
    "職業技能監控 1、2 的自訂程式碼圖示支援單獨匯出和匯入，包含程式碼、事件、更新間隔、音效和圖示設定。~修正無限服技能圖示懸浮提示因錨點受限而報錯。~仇恨監控的副本限定涵蓋所有地城和團隊副本，包括黑石塔。~無限服地城和團隊副本中的距離監控支援戰鬥內外的玩家和怪物目標。可使用法術、快捷列和物品射程估算距離，只有可靠下限時顯示「＞10」等數值，無可靠資料時顯示「—」。~無限服從暴雪 CDM 匯入的「解封之怒」在一個圖示上追蹤六種聖印迴響，切換對應圖示並顯示 1～3 層。手動迴響圖示依各自 Buff ID 比對，避免重複觸發。~改善原生光環、關聯效果和冷卻在戰鬥中僅觸發時顯示的處理。",
    "Klassenfertigkeitsüberwachung 1 und 2 können einzelne Symbole mit eigenem Code samt Ereignissen, Intervall, Ton und Einstellungen exportieren und importieren.~Tooltip-Fehler bei eingeschränkten Symbolen auf Forever behoben.~Die Instanzoption der Bedrohungsanzeige umfasst alle Dungeons und Schlachtzüge, einschließlich Schwarzfelsspitze.~Die Entfernungsanzeige auf Forever unterstützt Spieler und Gegner innerhalb und außerhalb des Kampfes in Dungeons und Schlachtzügen. Verfügbare Zauber-, Aktionsleisten- und Gegenstandsreichweiten liefern Schätzungen. Bei nur bekannter Untergrenze erscheint etwa ＞10, ohne zuverlässige Daten —.~Auf Forever verfolgt der aus dem Blizzard-CDM importierte Zauber „Unsealed Wrath“ alle sechs Siegelechos auf einem Symbol mit passender Grafik und 1–3 Stapeln. Einzelne Echos werden anhand ihrer Buff-ID unterschieden.~Die auslöseabhängige Anzeige nativer Auren, verknüpfter Effekte und Abklingzeiten im Kampf wurde verbessert.",
    "Les suivis de compétences 1 et 2 peuvent exporter et importer une icône à code personnalisé avec son code, ses événements, son intervalle, son son et ses réglages.~Correction des erreurs d’infobulle sur les icônes restreintes de Forever.~L’option d’instance du suivi de menace couvre tous les donjons et raids, dont le pic Rochenoire.~Sur Forever, le suivi de distance en donjon et raid prend en charge les joueurs et monstres en combat comme hors combat. Les portées disponibles servent à estimer la distance. Une borne minimale affiche par exemple ＞10, et l’absence de données fiables affiche —.~Sur Forever, « Unsealed Wrath » importé du CDM suit les six échos de sceau sur une icône avec leur apparence et 1 à 3 charges. Les icônes individuelles utilisent leur ID pour éviter les déclenchements en double.~Amélioration de l’affichage conditionnel des auras natives, effets liés et temps de recharge en combat.",
    "Los seguimientos de clase 1 y 2 permiten exportar e importar iconos individuales de código personalizado con su código, eventos, intervalo, sonido y ajustes.~Se corrigieron errores de información emergente en iconos restringidos de Forever.~La opción de instancias del seguimiento de amenaza incluye todas las mazmorras y bandas, incluida la Cumbre de Roca Negra.~En Forever, el seguimiento de distancia en mazmorras y bandas admite jugadores y monstruos dentro y fuera de combate. Usa los alcances disponibles para estimar la distancia, muestra una cota mínima como ＞10 o — si no hay datos fiables.~En Forever, Unsealed Wrath importado del CDM sigue los seis ecos de sello en un icono con su imagen y de 1 a 3 acumulaciones. Los iconos individuales se identifican por su ID para evitar activaciones duplicadas.~Se mejoró la visualización condicional de auras nativas, efectos vinculados y tiempos de reutilización en combate.",
    "I monitoraggi 1 e 2 consentono di esportare e importare singole icone con codice personalizzato, eventi, intervallo, suono e impostazioni.~Corretti errori dei suggerimenti sulle icone con restrizioni su Forever.~L’opzione istanze della minaccia include tutte le spedizioni e incursioni, incluso Picco Roccianera.~Su Forever il monitoraggio della distanza in spedizioni e incursioni supporta giocatori e mostri dentro e fuori dal combattimento. Usa le portate disponibili per stimare la distanza, mostra un limite inferiore come ＞10 oppure — quando mancano dati affidabili.~Su Forever, Unsealed Wrath importato dal CDM segue i sei echi del sigillo su un’unica icona con aspetto corrispondente e 1–3 accumuli. Le icone singole usano il proprio ID per evitare attivazioni duplicate.~Migliorata la visualizzazione condizionale di aure native, effetti collegati e ricariche in combattimento.",
    "Os monitores de habilidades 1 e 2 permitem exportar e importar ícones individuais de código personalizado com código, eventos, intervalo, som e ajustes.~Corrigidos erros de dica em ícones restritos no Forever.~A opção de instância do monitor de ameaça inclui todas as masmorras e raides, incluindo o Pico da Rocha Negra.~No Forever, o monitor de distância em masmorras e raides acompanha jogadores e monstros dentro e fora de combate. Usa alcances disponíveis para estimar a distância, mostra um limite mínimo como ＞10 ou — quando não há dados confiáveis.~No Forever, Unsealed Wrath importado do CDM acompanha os seis ecos de selo em um ícone com imagem correspondente e 1–3 acúmulos. Ícones individuais usam seus próprios IDs para evitar ativações duplicadas.~Melhorada a exibição condicional de auras nativas, efeitos vinculados e recargas em combate.",
    "Отслеживание умений 1 и 2 поддерживает экспорт и импорт отдельных значков с пользовательским кодом, событиями, интервалом, звуком и настройками.~Исправлены ошибки подсказок ограниченных значков на Forever.~Настройка показа угрозы в подземельях теперь охватывает все подземелья и рейды, включая Пик Чёрной горы.~На Forever расстояние до игроков и монстров в подземельях и рейдах отображается в бою и вне боя. Доступные радиусы дают оценку, известная нижняя граница отображается как ＞10, при отсутствии достоверных данных — как —.~На Forever импортированный из CDM Unsealed Wrath отслеживает шесть отголосков печатей одним значком с соответствующим изображением и 1–3 стаками. Отдельные значки сопоставляются по ID эффекта, чтобы избежать повторного срабатывания.~Улучшен условный показ встроенных аур, связанных эффектов и перезарядок в бою.",
    "직업 기술 추적 1과 2에서 사용자 코드 아이콘을 코드, 이벤트, 갱신 간격, 소리 및 설정과 함께 개별 내보내기와 가져오기를 할 수 있습니다.~Forever에서 제한된 아이콘의 툴팁 오류를 수정했습니다.~위협 수준의 인스턴스 전용 설정이 검은바위 첨탑을 포함한 모든 던전과 공격대에 적용됩니다.~Forever 던전과 공격대에서 전투 중과 비전투 중 플레이어 및 몬스터의 거리를 추적합니다. 사용 가능한 사거리로 거리를 추정하며 하한만 알면 ＞10처럼 표시하고 신뢰할 데이터가 없으면 —를 표시합니다.~Forever에서 CDM으로 가져온 Unsealed Wrath가 여섯 가지 문장 메아리를 하나의 아이콘에 해당 이미지와 1~3중첩으로 표시합니다. 개별 아이콘은 각 강화 효과 ID로 구분하여 중복 발동을 방지합니다.~전투 중 기본 오라, 연결된 효과와 재사용 대기시간의 조건부 표시를 개선했습니다.",
 },"|")},

{1159,"2026/12/03",table.concat({
    "Fixed gaps between trigger-only buff and debuff icons in Class Skill Tracking 1 and 2 during combat on Forever. Visible icons retain their configured order and spacing.~When aura information is restricted, centered rows compact from their original left edge and return to centered alignment when the information becomes readable.",
    "修复无限服职业技能监控 1、2 在战斗中「仅触发时显示」的增益和减益图标之间出现空位的问题，显示的图标保留设置的顺序和间距。~光环信息受限时，居中排列从原左边缘收拢，信息恢复可读后重新居中。",
    "修正無限服職業技能監控 1、2 在戰鬥中僅觸發時顯示的增益與減益圖示之間出現空位的問題，顯示的圖示保留設定的順序和間距。~光環資訊受限時，置中排列從原左邊緣收攏，資訊恢復可讀後重新置中。",
    "Lücken zwischen nur bei Auslösung angezeigten Stärkungs- und Schwächungszaubern in der Klassenfertigkeitsüberwachung 1 und 2 während des Kampfes auf Forever wurden behoben. Reihenfolge und Abstand bleiben erhalten.~Bei eingeschränkten Auradaten rücken zentrierte Reihen von der ursprünglichen linken Kante zusammen und werden wieder zentriert, sobald die Daten lesbar sind.",
    "Correction des espaces entre les icônes de buffs et débuffs affichées uniquement au déclenchement dans les suivis de compétences 1 et 2 en combat sur Forever. L’ordre et l’espacement sont conservés.~Lorsque les données d’aura sont restreintes, les rangées centrées se resserrent depuis leur bord gauche initial, puis se recentrent lorsque les données redeviennent lisibles.",
    "Se corrigieron los huecos entre los iconos de beneficios y perjuicios que solo se muestran al activarse en los seguimientos de clase 1 y 2 durante el combate en Forever. Se conservan el orden y el espaciado configurados.~Cuando la información de auras está restringida, las filas centradas se compactan desde su borde izquierdo original y vuelven a centrarse cuando se puede leer.",
    "Corretti gli spazi tra le icone di benefici e penalità mostrate solo all’attivazione nei monitoraggi 1 e 2 durante il combattimento su Forever. Ordine e distanza configurati vengono mantenuti.~Quando i dati delle aure sono limitati, le righe centrate si compattano dal bordo sinistro originale e tornano centrate quando i dati diventano leggibili.",
    "Corrigidos os espaços entre ícones de bônus e penalidades exibidos apenas quando ativados nos monitores de habilidades 1 e 2 durante o combate no Forever. A ordem e o espaçamento configurados são mantidos.~Quando os dados de aura estão restritos, as linhas centralizadas se agrupam a partir da borda esquerda original e voltam ao centro quando os dados ficam legíveis.",
    "Исправлены пустые места между значками усилений и ослаблений, отображаемых только при срабатывании, в отслеживании умений 1 и 2 во время боя на Forever. Порядок и интервалы сохраняются.~При ограниченном доступе к данным аур центрированные ряды сдвигаются от исходного левого края и снова центрируются, когда данные доступны.",
    "Forever 전투 중 직업 기술 추적 1과 2에서 발동 시에만 표시되는 강화 및 약화 효과 아이콘 사이에 빈자리가 생기는 문제를 수정했습니다. 설정한 순서와 간격이 유지됩니다.~오라 정보가 제한되면 가운데 정렬된 줄은 원래 왼쪽 가장자리부터 모이고, 정보를 읽을 수 있게 되면 다시 가운데 정렬됩니다.",
 },"|")},

{1158,"2026/12/02",table.concat({
    "Custom code in Class Skill Tracking 1 and 2 can declare TargetDebuffs to track multiple target debuffs with one native icon.~Fixed custom-code icons that returned hidden still showing a question mark, and restored returned stack counts.~Custom target debuff icons now respect “Show only when triggered.” When the option is off, the faded placeholder remains visible until a matching debuff is active.~Fixed confirmed inactive trigger-only icons leaving empty spaces in Class Skill Tracking 1 and 2. Remaining icons reflow in their existing order and spacing.",
    "职业技能监控 1、2 的自定义代码支持声明 TargetDebuffs，让多个目标减益共用一个原生监控图标。~修复自定义代码返回隐藏时仍显示问号图标的问题，同时恢复显示代码返回的层数。~自定义目标减益图标现在遵循「仅触发时显示」。未开启时保留褪色占位图标，匹配减益生效时显示正常图标。~修复职业技能监控 1、2 中已确认未触发的「仅触发时显示」图标仍然占位的问题，其余图标按原顺序和间距重新排列。",
    "職業技能監控 1、2 的自訂程式碼支援宣告 TargetDebuffs，讓多個目標減益共用一個原生監控圖示。~修正自訂程式碼回傳隱藏時仍顯示問號圖示的問題，並恢復顯示回傳的層數。~自訂目標減益圖示現在遵循「僅觸發時顯示」。未開啟時保留褪色的佔位圖示，符合的減益生效時顯示正常圖示。~修正職業技能監控 1、2 中已確認未觸發的圖示仍佔位的問題，其餘圖示依原順序和間距重新排列。",
    "Eigener Code der Klassenfertigkeitsüberwachung 1 und 2 kann TargetDebuffs angeben, um mehrere Ziel-Debuffs mit einem nativen Symbol zu verfolgen.~Ein Fragezeichensymbol bei verborgenem Code-Ergebnis wurde behoben. Zurückgegebene Stapelzahlen werden wieder angezeigt.~Eigene Ziel-Debuff-Symbole beachten nun die Option „Nur bei Auslösung anzeigen“. Andernfalls bleibt ein verblasstes Platzhaltersymbol sichtbar.~Bestätigt inaktive, auslöseabhängige Symbole hinterlassen keine Lücken mehr. Die übrigen Symbole rücken in ihrer Reihenfolge zusammen.",
    "Le code personnalisé des suivis de compétences 1 et 2 peut déclarer TargetDebuffs pour suivre plusieurs affaiblissements de cible avec une seule icône native.~Correction d’une icône de point d’interrogation affichée malgré un résultat masqué. Les nombres de charges renvoyés sont de nouveau affichés.~Les icônes personnalisées d’affaiblissements respectent « Afficher uniquement au déclenchement ». Sinon, une icône estompée reste visible jusqu’à l’activation.~Les icônes conditionnelles confirmées inactives ne laissent plus d’espace. Les autres se réorganisent selon leur ordre et leur espacement.",
    "El código personalizado de los seguimientos de clase 1 y 2 admite TargetDebuffs para seguir varios perjuicios del objetivo con un solo icono nativo.~Se corrigió la aparición de un icono de interrogación cuando el código devolvía oculto y se recuperó la visualización de acumulaciones.~Los iconos personalizados de perjuicios respetan «Mostrar solo al activarse». Si está desactivado, se conserva un icono atenuado hasta que se active el perjuicio.~Los iconos condicionales confirmados como inactivos ya no dejan huecos. Los demás se reorganizan con su orden y espaciado.",
    "Il codice personalizzato dei monitoraggi 1 e 2 può dichiarare TargetDebuffs per seguire più penalità del bersaglio con una sola icona nativa.~Corretta la comparsa del punto interrogativo quando il codice richiede di nascondere l’icona. Ripristinata la visualizzazione degli accumuli restituiti.~Le icone personalizzate delle penalità rispettano «Mostra solo all’attivazione». Se disattivata, rimane un’icona attenuata fino all’attivazione.~Le icone condizionali confermate inattive non lasciano più spazi. Le altre si riordinano mantenendo ordine e distanza.",
    "O código personalizado dos monitores de habilidades 1 e 2 aceita TargetDebuffs para acompanhar várias penalidades do alvo com um único ícone nativo.~Corrigido o ícone de interrogação exibido quando o código retornava oculto. As contagens retornadas voltaram a aparecer.~Ícones personalizados de penalidades seguem «Mostrar apenas quando ativado». Com a opção desativada, um ícone esmaecido permanece até a penalidade ativar.~Ícones condicionais confirmados como inativos não deixam mais espaços. Os demais se reorganizam na ordem e no espaçamento configurados.",
    "Пользовательский код отслеживания умений 1 и 2 поддерживает TargetDebuffs для нескольких ослаблений цели с одним встроенным значком.~Исправлено появление значка вопроса при скрытом результате кода. Возвращаемое число стаков снова отображается.~Пользовательские значки ослаблений учитывают настройку показа только при срабатывании. При выключенной настройке остаётся затемнённый значок.~Подтверждённо неактивные условные значки больше не оставляют пустых мест. Остальные перестраиваются с сохранением порядка и интервала.",
    "직업 기술 추적 1과 2의 사용자 코드에서 TargetDebuffs를 선언하여 여러 대상 약화 효과를 하나의 기본 아이콘으로 추적할 수 있습니다.~사용자 코드가 숨김을 반환해도 물음표 아이콘이 표시되던 문제를 수정하고 반환된 중첩 수 표시를 복구했습니다.~사용자 대상 약화 효과 아이콘에 ‘발동 시에만 표시’가 적용됩니다. 끄면 효과가 발동할 때까지 흐린 아이콘이 유지됩니다.~발동하지 않은 것으로 확인된 조건부 아이콘이 더 이상 빈자리를 차지하지 않으며 나머지 아이콘이 기존 순서와 간격으로 정렬됩니다.",
 },"|")},

{1154,"2026/12/02",table.concat({
    "Class Skill Tracking 1 and 2 now fade triggered spells during cooldown and show trigger-only entries while the spell is available.~Minimal mode adds target health and power bars, with power colors based on the target's resource and fixed metal trim. Each element can be hidden, and the target frame can be shown on mouseover.~Minimal mode now displays configurable target buffs above the target bars, with independent scale, position, icon limits, filtering and hiding.~Updated the minimal main-frame default layout and aligned player and target right-click areas with their health bars.~Removed the low-health red flashing effect from the target health bar in Minimal mode.",
    "职业技能监控 1 和 2 的触发法术在冷却时褪色。开启「仅触发时显示」后，法术触发可用时显示，冷却时隐藏。~极简模式新增目标生命条和能量条，能量颜色跟随目标资源类型，底部金属线固定显示。目标各项可单独隐藏，目标框体也可设置为仅鼠标悬浮时显示。~极简模式在目标条上方新增目标 Buff，可独立调整缩放、位置、图标数量、筛选和隐藏。~更新极简主框体默认布局，玩家与目标右键区域的宽度分别对齐各自的生命条。~移除极简模式目标生命条的低血量红色闪烁。",
    "職業技能監控 1 和 2 的觸發法術在冷卻時褪色，僅觸發時顯示的圖示在法術可用時顯示。~極簡模式新增目標生命與能量條，顏色依資源類型變化，金屬線固定顯示。目標項目可隱藏，框體可設為僅滑鼠懸停時顯示。~目標條上方新增可調整縮放、位置、數量、篩選和隱藏的目標增益。~更新極簡主框體預設佈局，玩家與目標右鍵區域對齊各自生命條。~移除極簡模式目標生命條的低血量紅色閃爍。",
    "Klassenfertigkeiten 1 und 2 blenden auslösbare Zauber während der Abklingzeit ab und zeigen auslöseabhängige Einträge bei Verfügbarkeit.~Der Minimalmodus erhält Ziel-Lebens- und Ressourcenleisten mit passenden Ressourcenfarben, festem Metallrand und Optionen zum Ausblenden oder Anzeigen beim Überfahren.~Zielstärkungen über den Leisten lassen sich unabhängig skalieren, positionieren, begrenzen, filtern und ausblenden.~Das Standardlayout wurde aktualisiert und die Rechtsklickbereiche an die Lebensleisten angepasst。~Das rote Blinken bei niedrigem Leben wurde von der Ziel-Lebensleiste im Minimalmodus entfernt.",
    "Les suivis de compétences 1 et 2 estompent les sorts déclenchés en recharge et affichent les entrées conditionnelles lorsqu’elles sont disponibles.~Le mode minimal ajoute les barres de vie et de ressource de la cible, avec couleurs adaptées, bordure fixe et options de masquage ou de survol.~Les buffs au-dessus des barres disposent de réglages de taille, position, nombre, filtre et visibilité.~Le modèle minimal et les zones de clic droit ont été ajustés.~Suppression du clignotement rouge de la barre de vie de la cible à faible santé en mode minimal.",
    "Los seguimientos de clase 1 y 2 atenúan los hechizos activados durante su reutilización y muestran las entradas condicionales cuando están disponibles.~El modo mínimo añade barras de salud y recurso del objetivo con colores según el recurso, borde fijo y opciones de ocultación o visualización al pasar el cursor.~Los beneficios sobre las barras permiten ajustar escala, posición, cantidad, filtro y visibilidad.~Se actualizó el diseño mínimo y se ajustaron las áreas de clic derecho a las barras de salud.~Se eliminó el parpadeo rojo por salud baja de la barra de salud del objetivo en el modo mínimo.",
    "Il monitoraggio delle abilità 1 e 2 attenua le magie attivate durante il recupero e mostra le voci condizionali quando disponibili.~La modalità minimale aggiunge barre salute e risorse del bersaglio con colori appropriati, bordo fisso e opzioni di visibilità al passaggio del mouse.~I benefici sopra le barre hanno impostazioni indipendenti per scala, posizione, quantità, filtro e visibilità.~Aggiornato il layout minimale e allineate le aree del clic destro alle barre della salute.~Rimosso il lampeggio rosso per salute bassa dalla barra della salute del bersaglio in modalità minimale.",
    "Os monitores de habilidades 1 e 2 esmaecem feitiços ativados durante a recarga e mostram entradas condicionais quando disponíveis.~O modo mínimo adiciona barras de vida e recurso do alvo com cores adequadas, borda fixa e opções para ocultar ou mostrar ao passar o mouse.~Os benefícios acima das barras permitem ajustar escala, posição, quantidade, filtro e visibilidade.~O layout mínimo e as áreas de clique direito foram ajustados às barras de vida.~Removido o piscar vermelho de vida baixa da barra de vida do alvo no modo mínimo.",
    "Отслеживание умений 1 и 2 затемняет сработавшие заклинания во время перезарядки и показывает условные значки при доступности.~В минимальном режиме добавлены полосы здоровья и ресурса цели с цветом ресурса, неподвижной отделкой и настройками скрытия и показа при наведении.~Для эффектов над полосами настраиваются масштаб, положение, число, фильтр и видимость.~Обновлён стандартный минимальный макет и ширина областей правого щелчка.~В минимальном режиме убрано красное мигание полосы здоровья цели при низком здоровье.",
    "직업 기술 추적 1과 2에서 발동 주문은 재사용 대기 중 흐려지며 조건부 아이콘은 사용 가능할 때 표시됩니다.~최소 모드에 대상 생명력과 자원 막대가 추가되었으며 자원 색상, 고정 장식, 숨김과 마우스오버 표시를 지원합니다.~대상 막대 위 강화 효과의 크기, 위치, 개수, 필터와 표시 여부를 조절할 수 있습니다.~최소 모드 기본 배치와 우클릭 영역을 생명력 막대에 맞게 조정했습니다.~최소 모드에서 대상의 생명력이 낮을 때 생명력 막대가 붉게 깜빡이는 효과를 제거했습니다.",
 },"|")},

{1143,"2026/12/02",table.concat({
    "Class Skill Tracking 1 and 2 and Teammate Buff Tracking can select same-name spells from the input icon menu and follow recognized ranks.~Improved combat visibility for trigger-only aura icons on Forever and protected aura handling in Raid Vulnerability and Missing Buff tracking.~Fixed a spell selection menu hover error on clients without MouseIsOver.",
    "职业技能监控 1、2 和获取队友 Buff 监控可通过输入框图标的菜单选择同名法术，并在能识别时跟随同一法术的等级。~改进无限服战斗中「仅触发时显示」的光环图标，以及团队易伤和 Buff 缺失监控对受保护光环的处理。~修复部分客户端法术候选菜单悬浮报错。",
    "職業技能監控 1、2 和獲取隊友 Buff 監控可透過輸入框圖示選擇同名法術，並在可辨識時跟隨同一法術的等級。~改善無限服戰鬥中僅觸發時顯示的光環圖示，以及團隊易傷和 Buff 缺失監控對受保護光環的處理。~修正部分客戶端法術候選選單懸浮時的錯誤。",
    "Klassenfertigkeitsüberwachung 1 und 2 sowie Gruppenbuff-Überwachung erlauben die Auswahl gleichnamiger Zauber und folgen erkannten Rängen.~Verbesserte Sichtbarkeit auslöseabhängiger Auren im Kampf auf Forever sowie die Verarbeitung geschützter Auren bei Verwundbarkeit und fehlenden Buffs.~Ein Fehler beim Überfahren des Zauberauswahlmenüs auf bestimmten Clients wurde behoben。",
    "Les suivis de compétences 1 et 2 et de buffs alliés permettent de choisir parmi les sorts homonymes et de suivre leurs rangs reconnus.~Amélioration de l’affichage en combat des auras déclenchées sur Forever et du traitement des auras protégées pour les vulnérabilités et buffs manquants.~Correction d’une erreur au survol du menu des sorts sur certains clients.",
    "Los seguimientos de clase 1 y 2 y de beneficios de aliados permiten elegir hechizos con el mismo nombre y seguir sus rangos reconocidos.~Se mejoró la visibilidad en combate de auras activadas en Forever y el manejo de auras protegidas en vulnerabilidades y beneficios ausentes.~Se corrigió un error al pasar el cursor sobre el menú de hechizos en algunos clientes.",
    "Il monitoraggio delle abilità 1 e 2 e dei buff alleati permette di scegliere magie omonime e seguirne i gradi riconosciuti.~Migliorata la visibilità in combattimento delle aure attivate su Forever e la gestione delle aure protette per vulnerabilità e buff mancanti.~Corretto un errore al passaggio del mouse sul menu delle magie su alcuni client.",
    "Os monitores de habilidades 1 e 2 e de bônus aliados permitem escolher feitiços com o mesmo nome e acompanhar os graus reconhecidos.~Melhorada a exibição em combate de auras ativadas no Forever e o tratamento de auras protegidas em vulnerabilidade e bônus ausentes.~Corrigido um erro ao passar o mouse sobre o menu de feitiços em alguns clientes.",
    "В отслеживании умений 1 и 2 и эффектов союзников можно выбирать одноимённые заклинания и отслеживать распознанные ранги.~Улучшено отображение сработавших аур в бою на Forever и обработка защищённых аур в отслеживании уязвимостей и отсутствующих эффектов.~Исправлена ошибка при наведении на меню выбора заклинаний в некоторых клиентах.",
    "직업 기술 추적 1·2와 아군 강화 효과 추적에서 이름이 같은 주문을 선택하고 확인된 등급을 따라갑니다.~Forever 전투 중 발동 시에만 표시되는 오라와 취약 효과·누락 강화 효과의 보호된 오라 처리를 개선했습니다.~일부 클라이언트에서 주문 선택 메뉴에 마우스를 올릴 때 발생하던 오류를 수정했습니다.",
 },"|")},
{1138,"2026/12/01",table.concat({
    "In Class Skill Tracking 1 and 2, Follow Blizzard CDM is a fixed type for entries imported from CDM on supported clients. Manually created entries use regular tracking types, and older manual CDM entries switch to Spell Cooldown.~The WM world marker button is now available only on Retail and Forever, including in the Design preview.~Moved the Chinese client’s censorship filter toggle to Feature Extensions in MangUITools.",
    "职业技能监控 1 和 2 中，支持 CDM 的客户端上，从 CDM 导入的图标固定为「跟随暴雪CDM」。手动创建的图标使用普通监控类型，旧版手动设为 CDM 的条目会改回「法术冷却」。~WM 地标按钮仅在正式服和无限服提供，设计预览也遵循此规则。~中文客户端的「反和谐」开关移至 MangUITools 的「功能拓展」。",
    "職業技能監控 1 和 2 中，支援 CDM 的客戶端上，從 CDM 匯入的圖示固定為「跟隨暴雪 CDM」。手動建立的圖示使用一般監控類型，舊版手動選擇 CDM 的項目會改為「法術冷卻」。~WM 地標按鈕僅在正式服與無限服提供，設計預覽亦同。~中文客戶端的「反和諧」開關移至 MangUITools 的「功能拓展」。",
    "In der Klassenfertigkeitsüberwachung 1 und 2 ist Blizzard-CDM auf unterstützten Clients für importierte Einträge fest eingestellt. Manuelle Einträge verwenden reguläre Typen, ältere manuelle CDM-Einträge wechseln zu Zauberabklingzeit.~Die WM-Schaltfläche und ihre Designvorschau sind nur in Retail und Forever verfügbar.~Der Zensurfilter des chinesischen Clients befindet sich jetzt unter Funktionserweiterungen in MangUITools.",
    "Dans les suivis de compétences 1 et 2, les entrées importées depuis le CDM conservent leur type sur les clients compatibles. Les entrées manuelles utilisent les types ordinaires et les anciennes entrées CDM manuelles passent au suivi de recharge du sort.~Le bouton WM et son aperçu sont réservés à Retail et Forever.~Le réglage du filtre de censure du client chinois a été déplacé dans les extensions de MangUITools.",
    "En los seguimientos de clase 1 y 2, Seguir el CDM de Blizzard es un tipo fijo para las entradas importadas del CDM en clientes compatibles. Las entradas manuales usan tipos normales y las antiguas entradas CDM manuales pasan a Reutilización del hechizo.~El botón WM y su vista previa solo están disponibles en Retail y Forever.~El ajuste del filtro de censura del cliente chino se movió a Extensiones de MangUITools.",
    "Nel monitoraggio delle abilità di classe 1 e 2, la modalità CDM di Blizzard è fissa per le voci importate sui client compatibili. Le voci manuali usano i tipi normali e le vecchie voci CDM manuali passano a Recupero della magia.~Il pulsante WM e la relativa anteprima sono disponibili solo in Retail e Forever.~L’opzione del filtro di censura del client cinese è stata spostata nelle estensioni di MangUITools.",
    "Nos monitores de habilidades de classe 1 e 2, Seguir o CDM da Blizzard é um tipo fixo para entradas importadas do CDM em clientes compatíveis. Entradas manuais usam tipos comuns e entradas manuais antigas do CDM passam para Recarga do feitiço.~O botão WM e sua prévia estão disponíveis apenas no Retail e no Forever.~O ajuste do filtro de censura do cliente chinês foi movido para Extensões do MangUITools.",
    "В отслеживании классовых умений 1 и 2 записи, импортированные из CDM, сохраняют фиксированный тип на поддерживаемых клиентах. Ручные записи используют обычные типы, а прежние ручные записи CDM переключаются на перезарядку заклинания.~Кнопка WM и её предпросмотр доступны только в Retail и Forever.~Настройка фильтра цензуры китайского клиента перенесена в расширения MangUITools.",
    "직업 기술 추적 1과 2에서 지원 클라이언트의 CDM 가져오기 항목은 CDM 추적 유형으로 고정됩니다. 직접 만든 항목은 일반 유형을 사용하며 기존 수동 CDM 항목은 주문 재사용 대기시간으로 전환됩니다.~WM 지면 징표 버튼과 디자인 미리 보기는 본섭과 Forever에서만 제공됩니다.~중국 클라이언트의 검열 필터 설정을 MangUITools의 기능 확장으로 옮겼습니다.",
 },"|")},
{1135,"2026/12/01",table.concat({
    "Rebuilt Class Skill Tracking as two independent rows saved per character and talent setup, with editable icon previews, cooldown manager imports and auto-sync, and action-bar keypress highlights.~Expanded aura and equipment tracking: show aura time before remaining cooldown, show stacks only for Buff/Debuff entries, and support trigger and maximum-stack glows in combat.~Rebuilt Teammate Buff, Raid Vulnerability, Missing Buff and Common Item tracking editors. Added name-based teammate buff matching, missing-effect reminders, early Buff warnings and direct main-hand/off-hand poison use.~Standard and Minimal modes share module settings while retaining separate main frames and positions. Updated Design controls and previews.~Added ground world markers and restored Alt-click invitations from chat. Fixed class coloring on the target-of-target health bar in instances.~Reduced redundant monitor updates in raids and improved Masque support for cooldown swipes and outward icon glows.",
    "重做职业技能监控，提供两组独立监控，按角色与天赋保存。预览可编辑图标，支持导入和自动同步暴雪冷却管理器，以及动作条按键高光。~完善光环和装备计时：优先显示光环剩余时间，随后显示剩余冷却。层数仅在 Buff/Debuff 类型显示，触发发光与最大层数发光支持战斗中显示。~重做获取队友 Buff、团队易伤、Buff 缺失及常用物品监控的编辑界面。支持按名称识别队友 Buff、易伤缺失提醒、Buff 提前提醒，以及左右键直接为主副手涂毒。~标准与极简模式共用模块设置，分别保存主框体和摆放位置。更新设计页控件和预览。~新增地标放置工具，恢复 Alt+左键点击聊天角色名邀请组队，修复副本中目标的目标生命条职业着色。~减少团本中重复的监控更新，改进 Masque 冷却刷和图标外发光。",
    "重做職業技能監控，提供兩組獨立監控，依角色與天賦儲存，支援預覽編輯、冷卻管理器匯入與自動同步，以及快捷鍵高亮。~優先顯示光環時間，其後顯示冷卻；僅 Buff/Debuff 顯示層數，戰鬥中可顯示觸發與最大層數發光。~重做隊友增益、團隊易傷、缺失增益和常用物品編輯，支援名稱辨識、缺失和提前提醒，以及左右鍵替主副手塗毒。~標準與極簡模式共用模組設定，主框架和位置分別儲存；更新設計控制項與預覽。~新增地標、恢復聊天 Alt 點擊邀請，修正副本中目標的目標職業色。~減少團隊副本的重複更新，改善 Masque 冷卻動畫和外發光。",
    "Zwei unabhängige Fertigkeitsleisten pro Charakter und Talenten mit bearbeitbarer Vorschau, Import und automatischer Synchronisierung sowie Tastendruck-Effekt.~Auralaufzeit vor Abklingzeit; Stapel nur bei Buffs und Debuffs. Auslöse- und Stapelleuchten funktionieren im Kampf.~Neue Editoren für Gruppenbuffs, Verwundbarkeit, fehlende Buffs und häufige Gegenstände, mit Namensabgleich, Warnungen und Gift für beide Hände.~Standard und Minimal teilen Moduleinstellungen und behalten getrennte Hauptrahmen und Positionen. Design und Vorschau wurden überarbeitet.~Weltmarkierungen und Alt-Klick-Einladungen im Chat; korrigierte Klassenfarbe für das Ziel des Ziels in Instanzen.~Weniger Aktualisierungen im Schlachtzug und bessere Masque-Effekte für Abklingzeiten und Außenleuchten.",
    "Deux barres de suivi indépendantes par personnage et talents, avec aperçu éditable, importation, synchronisation et retour visuel au clavier.~La durée de l’aura précède la recharge; seuls les buffs et débuffs affichent des charges. Les lueurs de déclenchement et de cumul fonctionnent en combat.~Nouveaux éditeurs pour buffs alliés, vulnérabilités, buffs manquants et objets courants, avec recherche par nom, alertes et poison pour les deux mains.~Les modes standard et minimal partagent les réglages, avec cadres principaux et positions distincts. L’aperçu et les commandes ont été revus.~Marqueurs au sol, invitations via Alt-clic dans le chat et correction de la couleur de classe de la cible de la cible en instance.~Moins de mises à jour en raid et meilleure prise en charge Masque des recharges et des lueurs externes.",
    "Dos filas de seguimiento independientes por personaje y talentos, con vista previa editable, importación, sincronización y destello al pulsar una tecla.~Primero se muestra el tiempo del aura y luego la reutilización. Solo los beneficios y perjuicios muestran acumulaciones; los brillos funcionan en combate.~Nuevos editores para beneficios de aliados, vulnerabilidades, beneficios ausentes y objetos habituales, con búsqueda por nombre, avisos y veneno para ambas manos.~Los modos estándar y mínimo comparten ajustes de módulos y guardan marcos principales y posiciones por separado. Se actualizó la vista previa.~Marcadores de suelo, invitaciones con Alt-clic en el chat y corrección del color de clase del objetivo del objetivo en instancias.~Menos actualizaciones en banda y mejoras de Masque para reutilizaciones y brillos exteriores.",
    "Due barre indipendenti per personaggio e talenti, con anteprima modificabile, importazione, sincronizzazione e riscontro alla pressione dei tasti.~Il tempo dell’aura precede il recupero; le accumulazioni appaiono solo per buff e debuff. I bagliori di attivazione e accumulo funzionano in combattimento.~Nuovi editor per buff alleati, vulnerabilità, buff mancanti e oggetti comuni, con ricerca per nome, avvisi e veleno per entrambe le mani.~Le modalità standard e minima condividono le impostazioni dei moduli e conservano riquadri principali e posizioni separati. Anteprima aggiornata.~Marcatori a terra, inviti con Alt-clic in chat e correzione del colore di classe del bersaglio del bersaglio nelle istanze.~Meno aggiornamenti in incursione e supporto Masque migliore per recuperi e bagliori esterni.",
    "Duas barras independentes por personagem e talentos, com prévia editável, importação, sincronização e destaque por tecla.~A duração da aura vem antes da recarga; acúmulos só aparecem em bônus e penalidades. Os brilhos de ativação e acúmulo funcionam em combate.~Novos editores de bônus aliados, vulnerabilidades, bônus ausentes e itens comuns, com busca por nome, avisos e veneno para ambas as mãos.~Os modos padrão e mínimo compartilham configurações e guardam quadros principais e posições separados. Prévia atualizada.~Marcadores de chão, convites com Alt-clique no bate-papo e correção da cor de classe do alvo do alvo em instâncias.~Menos atualizações em raides e melhorias do Masque para recargas e brilhos externos.",
    "Две независимые панели для персонажа и талантов с редактируемым предпросмотром, импортом, синхронизацией и подсветкой нажатия.~Время ауры отображается перед временем восстановления; стаки есть только у эффектов. Подсветка срабатывания и стаков работает в бою.~Новые редакторы эффектов союзников, уязвимостей, отсутствующих эффектов и предметов, с поиском по имени, предупреждениями и ядами для обеих рук.~Обычный и минимальный режимы используют общие настройки модулей, но отдельные основные рамки и позиции. Предпросмотр обновлён.~Наземные метки, приглашения по Alt-клику в чате и исправление цвета класса цели цели в подземельях.~Меньше обновлений в рейде; улучшены анимации восстановления и внешнее свечение Masque.",
    "캐릭터 및 특성별 독립 추적 바 두 개와 편집 가능한 미리 보기, 재사용 대기시간 가져오기·동기화 및 키 입력 강조를 추가했습니다.~오라 시간이 재사용 대기시간보다 먼저 표시되며 중첩은 강화·약화 효과에만 표시됩니다. 발동 및 최대 중첩 강조는 전투 중에도 작동합니다.~아군 강화 효과, 취약 효과, 누락 효과 및 자주 쓰는 아이템 편집을 개편했습니다. 이름 인식, 경고 및 양손 무기 독 바르기를 지원합니다.~표준과 간소화 모드는 모듈 설정을 공유하며 기본 프레임과 위치는 따로 저장합니다. 미리 보기를 개선했습니다.~바닥 징표와 채팅 Alt 클릭 초대를 추가하고 인스턴스에서 대상의 대상 직업 색상을 수정했습니다.~공격대의 중복 갱신을 줄이고 Masque 재사용 대기시간과 바깥쪽 빛 효과를 개선했습니다.",
 },"|")},
{1038,"2026/11/27",table.concat({
    "Combat voice effects now play only while you are in combat.~The raid-mark atlas is restored and reduced to 1024×1024.~Standardized duplicate textures while preserving existing texture paths and settings.~Converted 103 PNG and TGA textures to BLP2 with DXT5 compression and 8-bit alpha, reducing their combined size from about 15 MB to 9.1 MB.~Moved Voice Enhancement audio into the optional MangUI Voice Pack. Install and enable the separate pack to play or preview voices. Existing voice settings are retained.",
    "修复攻击音效增强在非战斗时偶尔播放的问题，现在仅在战斗中自动触发。~恢复团队标记图集并缩小至 1024×1024。~整理重复贴图，同时保留旧贴图路径和已有设置。~将 103 张 PNG 和 TGA 贴图转为 BLP2，采用 DXT5 压缩和 8 位透明通道，合计体积从约 15 MB 降至 9.1 MB。~人声增强音频拆分到独立的可选插件 MangUI Voice Pack。安装并启用音频包后可播放和试听，已有的人声设置会保留。",
    "修正攻擊音效增強偶爾在非戰鬥時播放的問題，現在只會在戰鬥中自動觸發。~恢復團隊標記圖集並縮小至 1024×1024。~整理重複貼圖，同時保留舊貼圖路徑與既有設定。~將 103 張 PNG 和 TGA 貼圖轉為 BLP2，採用 DXT5 壓縮和 8 位元透明色版，合計大小從約 15 MB 降至 9.1 MB。~人聲增強音訊拆分至獨立的選用插件 MangUI Voice Pack。安裝並啟用音訊包後可播放及試聽，既有設定會保留。",
    "Kampfstimmen werden außerhalb des Kampfes nicht mehr versehentlich abgespielt.~Das Schlachtzugsmarkierungs-Atlas ist wiederhergestellt und auf 1024×1024 verkleinert.~Doppelte Texturen wurden bereinigt, vorhandene Pfade und Einstellungen bleiben erhalten.~103 PNG- und TGA-Texturen wurden in BLP2 mit DXT5 und 8-Bit-Alpha konvertiert. Ihre Gesamtgröße sank von rund 15 MB auf 9,1 MB.~Die Audiodateien der Stimmerweiterung liegen nun im optionalen MangUI Voice Pack. Für Wiedergabe und Vorschau das Paket installieren und aktivieren. Vorhandene Einstellungen bleiben erhalten.",
    "Correction des sons de combat parfois joués hors combat.~L’atlas des marqueurs de raid est restauré et réduit à 1024×1024.~Les textures en double sont regroupées, tout en conservant les chemins et réglages existants.~103 textures PNG et TGA ont été converties en BLP2 avec compression DXT5 et alpha 8 bits. Leur taille totale passe d’environ 15 Mo à 9,1 Mo.~Les fichiers audio sont désormais dans le module facultatif MangUI Voice Pack. Installez et activez-le pour écouter les voix et leurs aperçus. Les réglages existants sont conservés.",
    "Se corrigió la reproducción ocasional de sonidos de combate fuera del combate.~Se restauró el atlas de marcas de banda y se redujo a 1024×1024.~Se organizaron las texturas duplicadas conservando las rutas y los ajustes existentes.~Se convirtieron 103 texturas PNG y TGA a BLP2 con compresión DXT5 y alfa de 8 bits. Su tamaño total se redujo de unos 15 MB a 9,1 MB.~Los audios de las voces ahora están en MangUI Voice Pack, un complemento opcional. Instálalo y actívalo para oír las voces y las muestras. Se conservan los ajustes.",
    "Corretto il raro avvio dei suoni di combattimento fuori dal combattimento.~L’atlante dei simboli incursione è stato ripristinato e ridotto a 1024×1024.~Le texture duplicate sono state riordinate mantenendo percorsi e impostazioni esistenti.~Convertite 103 texture PNG e TGA in BLP2 con compressione DXT5 e alfa a 8 bit. La dimensione totale è scesa da circa 15 MB a 9,1 MB.~L’audio delle voci è ora nel componente opzionale MangUI Voice Pack. Installalo e attivalo per ascoltare voci e anteprime. Le impostazioni esistenti vengono conservate.",
    "Corrigida a reprodução ocasional de sons de combate fora do combate.~O atlas de marcas de raide foi restaurado e reduzido para 1024×1024.~As texturas duplicadas foram organizadas sem alterar caminhos e configurações existentes.~103 texturas PNG e TGA foram convertidas para BLP2 com compressão DXT5 e alfa de 8 bits. O tamanho total caiu de cerca de 15 MB para 9,1 MB.~Os áudios de voz agora estão no complemento opcional MangUI Voice Pack. Instale e ative o pacote para reproduzir e ouvir amostras. As configurações existentes são mantidas.",
    "Исправлено случайное воспроизведение боевых звуков вне боя.~Атлас меток рейда восстановлен и уменьшен до 1024×1024.~Дубликаты текстур упорядочены, существующие пути и настройки сохранены.~103 текстуры PNG и TGA переведены в BLP2 со сжатием DXT5 и 8-битным альфа-каналом. Общий размер уменьшился примерно с 15 до 9,1 МБ.~Аудиофайлы озвучки вынесены в необязательное дополнение MangUI Voice Pack. Установите и включите его для воспроизведения и прослушивания. Настройки сохраняются.",
    "비전투 중 가끔 전투 음성이 재생되던 문제를 수정했습니다.~공격대 징표 아틀라스를 복원하고 1024×1024로 줄였습니다.~기존 경로와 설정을 유지하면서 중복 텍스처를 정리했습니다.~PNG 및 TGA 텍스처 103개를 DXT5 압축과 8비트 알파를 사용하는 BLP2로 변환했습니다. 전체 크기가 약 15 MB에서 9.1 MB로 줄었습니다.~음성 강화 오디오를 선택 애드온 MangUI Voice Pack으로 분리했습니다. 재생과 미리 듣기를 사용하려면 팩을 설치하고 활성화하세요. 기존 설정은 유지됩니다.",
},"|")},
{1026,"2026/11/27",table.concat({
    "Moved Voice Enhancement audio into the optional MangUI Voice Pack. Install and enable the separate pack to play or preview voices. Existing voice settings are retained.~Improved Common Item Tracking click coverage by placing its buttons above unit frames.",
    "人声增强音频拆分到独立的可选插件 MangUI Voice Pack。安装并启用音频包后可播放和试听，已有的人声设置会保留。~提高常用物品监控的按钮层级，改善图标下半部的点击响应。",
    "人聲增強音訊拆分至獨立的選用插件 MangUI Voice Pack。安裝並啟用音訊包後可播放及試聽，既有設定會保留。~提高常用物品監控按鈕的層級，改善圖示下半部的點擊回應。",
    "Die Audiodateien der Stimmerweiterung liegen nun im optionalen MangUI Voice Pack. Für Wiedergabe und Vorschau das Paket installieren und aktivieren. Vorhandene Einstellungen bleiben erhalten.~Die Schaltflächen für häufige Gegenstände liegen über den Einheitenfenstern und sind leichter anklickbar.",
    "Les fichiers audio sont désormais dans le module facultatif MangUI Voice Pack. Installez et activez-le pour écouter les voix et leurs aperçus. Les réglages existants sont conservés.~Les boutons des objets courants passent au-dessus des cadres d’unité pour mieux répondre aux clics.",
    "Los audios de las voces ahora están en MangUI Voice Pack, un complemento opcional. Instálalo y actívalo para oír las voces y las muestras. Se conservan los ajustes.~Los botones de objetos habituales quedan por encima de los marcos de unidad para mejorar la respuesta a los clics.",
    "L’audio delle voci è ora nel componente opzionale MangUI Voice Pack. Installalo e attivalo per ascoltare voci e anteprime. Le impostazioni esistenti vengono conservate.~I pulsanti degli oggetti comuni sono ora sopra i riquadri delle unità per rispondere meglio ai clic.",
    "Os áudios de voz agora estão no complemento opcional MangUI Voice Pack. Instale e ative o pacote para reproduzir e ouvir amostras. As configurações existentes são mantidas.~Os botões de itens comuns ficam acima dos quadros de unidade para melhorar a resposta aos cliques.",
    "Аудиофайлы озвучки вынесены в необязательное дополнение MangUI Voice Pack. Установите и включите его для воспроизведения и прослушивания. Настройки сохраняются.~Кнопки часто используемых предметов теперь находятся выше рамок целей и лучше реагируют на щелчки.",
    "음성 강화 오디오를 선택 애드온 MangUI Voice Pack으로 분리했습니다. 재생과 미리 듣기를 사용하려면 팩을 설치하고 활성화하세요. 기존 설정은 유지됩니다.~자주 쓰는 아이템 버튼을 유닛 프레임 위에 배치해 클릭 반응을 개선했습니다.",
},"|")},
{1024,"2026/11/26",table.concat({
    "Minimal mode now uses Standard mode’s colors for power and third resources.~Out of combat, drag items from bags to add or replace them, drag between slots to reorder, or drop an icon on empty space to remove it.~Tracked temporary weapon enhancements apply to the main hand on left-click and the off hand on right-click.~Party buffs and debuffs stay visible in combat and retain their ordering. Stacks of two or more appear at the bottom right above cooldown shading and skins.~Party frames can enable Blizzard’s global mouseover casting option for existing action-bar keybinds.~With 3D portraits enabled, unit frames use 3D out of combat and 2D in combat. Unavailable models fall back to the correct unit’s 2D portrait.~Added Masque groups for tracking icons, unit auras, and cast icons.~Happy pets have no happiness icon. Content pets show yellow; unhappy pets show red.~Alt-right-clicking a friendly player model opens its context menu.~Renamed Missing Raid Buff Tracking in the Chinese interface.~Improved target-of-target health-bar class colors in instances when the client provides protected class data.",
    "极简模式的能量与第三资源配色和标准模式一致。~脱战时，常用物品监控支持从背包拖入新增或替换、在格子间拖动排序，拖到空白处移除。~常用物品监控中的磨刀石、平衡石、武器油等已识别的临时强化，左键用到主手，右键用到副手。~队伍 Buff 和 Debuff 在战斗中继续显示，进出战斗采用一致的排序。两层起在图标右下角显示层数，数字位于冷却遮罩和皮肤上方。~队伍框体新增游戏全局的鼠标指向施法开关，可用原动作条快捷键对悬停队友施法。~启用 3D 头像后，单位框体脱战显示 3D、战斗中显示 2D。模型无法加载时使用对应单位的 2D 头像。~监控图标、单位光环及施法图标接入 Masque 的独立皮肤分组。~宠物快乐时隐藏快乐值图标，满足时显示黄色，不高兴时显示红色。~Alt＋右键点击友方玩家角色模型可打开菜单。~中文界面的「团队Buff缺失监控」更名为「Buff缺失监控」。~改进副本内目标的目标职业色，客户端提供受保护的职业数据时，生命条也可应用职业色。",
    "極簡模式的能量與第三資源配色和標準模式一致。~脫戰時，可從背包拖入新增或替換常用物品、在格子間拖曳排序，或拖到空白處移除。~常用物品監控中的磨刀石、平衡石與武器油等臨時強化，左鍵用於主手，右鍵用於副手。~隊伍增益與減益在戰鬥中持續顯示，進出戰鬥採用一致排序。兩層起在圖示右下角顯示，數字位於冷卻遮罩與外觀上方。~隊伍框架新增遊戲全域滑鼠指向施法開關，可用原快捷鍵對游標下的隊友施法。~啟用 3D 頭像後，單位框架脫戰顯示 3D、戰鬥中顯示 2D。模型無法載入時顯示該單位的 2D 頭像。~監控圖示、單位光環及施法圖示加入 Masque 的獨立外觀群組。~寵物快樂時隱藏快樂值圖示，滿足時顯示黃色，不高興時顯示紅色。~Alt＋右鍵點擊友方玩家角色模型可開啟選單。~中文介面的「團隊Buff缺失監控」更名為「Buff缺失監控」。~改善副本內目標的目標職業色，客戶端提供受保護的職業資料時，生命條也可套用職業色。",
    "Der Minimalmodus nutzt die Ressourcenfarben des Standardmodus.~Außerhalb des Kampfes lassen sich häufige Gegenstände aus Taschen hinzufügen, ersetzen, umsortieren und auf freier Fläche entfernen.~Temporäre Waffenverstärkungen werden per Linksklick auf die Waffenhand und per Rechtsklick auf die Schildhand angewendet.~Gruppeneffekte bleiben im Kampf sichtbar und behalten ihre Reihenfolge. Ab zwei Stapeln steht die Zahl unten rechts über Abklinganzeige und Skin.~Gruppenrahmen bieten Blizzards globale Mouseover-Option für vorhandene Tastenbelegungen.~Bei aktivierten 3D-Porträts erscheinen außerhalb des Kampfes 3D-Modelle und im Kampf 2D-Porträts. Fehlt das Modell, erscheint das 2D-Porträt der Einheit.~Eigene Masque-Gruppen für Anzeigen, Einheitenauren und Zaubersymbole hinzugefügt.~Glückliche Begleiter zeigen kein Symbol, zufriedene ein gelbes und unglückliche ein rotes.~Alt-Rechtsklick auf ein freundliches Spielermodell öffnet das Kontextmenü.~Die Anzeige für fehlende Buffs wurde in der chinesischen Oberfläche umbenannt.~Klassenfarben des Ziel-des-Ziels in Instanzen bei geschützten Klassendaten verbessert.",
    "Le mode minimal reprend les couleurs de ressources du mode standard.~Hors combat, glissez les objets des sacs pour les ajouter ou les remplacer, réordonnez-les ou déposez-les dans une zone vide pour les retirer.~Appliquez les améliorations temporaires à la main droite avec un clic gauche et à la main gauche avec un clic droit.~Les effets de groupe restent visibles et conservent leur ordre en combat. Dès deux cumuls, le nombre apparaît en bas à droite au-dessus du masque et de l’habillage.~Les cadres de groupe proposent l’option Blizzard d’incantation au survol avec les raccourcis existants.~Les portraits 3D sont affichés hors combat et passent en 2D en combat. Si le modèle est indisponible, le portrait 2D de l’unité est utilisé.~Ajout de groupes Masque pour les icônes de suivi, les auras et les sorts en cours d’incantation.~L’icône de satisfaction est masquée pour les familiers heureux, jaune pour les contents et rouge pour les mécontents.~Alt-clic droit sur le modèle d’un joueur allié ouvre son menu contextuel.~Le suivi des améliorations manquantes a été renommé dans l’interface chinoise.~Amélioration des couleurs de classe de la cible de la cible en instance lorsque les données de classe sont protégées.",
    "El modo minimalista usa los colores de recursos del modo estándar.~Fuera de combate, arrastra objetos desde las bolsas para añadirlos o sustituirlos, reordénalos o suéltalos en un espacio vacío para quitarlos.~Las mejoras temporales de armas se aplican a la mano derecha con clic izquierdo y a la izquierda con clic derecho.~Los efectos de grupo siguen visibles y conservan su orden en combate. Desde dos acumulaciones, el número aparece abajo a la derecha por encima de la recarga y la apariencia.~Los marcos de grupo ofrecen la opción global de lanzar hechizos sobre el aliado bajo el cursor con los atajos existentes.~Los retratos usan 3D fuera de combate y 2D en combate. Si el modelo no está disponible, se usa el retrato 2D de la unidad.~Se añadieron grupos de Masque para iconos de seguimiento, auras e iconos de lanzamiento.~La felicidad de las mascotas se oculta si están felices, es amarilla si están satisfechas y roja si están descontentas.~Alt y clic derecho en el modelo de un jugador amistoso abren su menú contextual.~Se cambió el nombre del seguimiento de beneficios ausentes en la interfaz china.~Se mejoraron los colores de clase del objetivo del objetivo en instancias con datos de clase protegidos.",
    "La modalità minimale usa i colori delle risorse della modalità standard.~Fuori combattimento puoi aggiungere o sostituire oggetti trascinandoli dalle sacche, riordinarli o rimuoverli trascinandoli in uno spazio vuoto.~Applica i potenziamenti temporanei alla mano primaria con il clic sinistro e alla mano secondaria con il destro.~Gli effetti del gruppo restano visibili e mantengono l’ordine in combattimento. Da due accumuli, il numero appare in basso a destra sopra ricarica e tema.~I riquadri del gruppo offrono l’opzione globale di lancio al passaggio del mouse con le scorciatoie esistenti.~I ritratti sono in 3D fuori combattimento e in 2D in combattimento. Se il modello non è disponibile, appare il ritratto 2D dell’unità.~Aggiunti gruppi Masque per icone di monitoraggio, aure e lancio.~L’icona è nascosta per le mascotte felici, gialla per quelle contente e rossa per quelle scontente.~Alt e clic destro sul modello di un giocatore amico aprono il menu contestuale.~Rinominato il monitoraggio dei potenziamenti mancanti nell’interfaccia cinese.~Migliorati i colori di classe del bersaglio del bersaglio nelle istanze in presenza di dati di classe protetti.",
    "O modo minimalista usa as cores de recursos do modo padrão.~Fora de combate, arraste itens das bolsas para adicionar ou substituir, mova entre espaços para ordenar ou solte em uma área vazia para remover.~Aplique melhorias temporárias à mão principal com clique esquerdo e à secundária com clique direito.~Os efeitos do grupo continuam visíveis e mantêm a ordem em combate. A partir de dois acúmulos, o número aparece no canto inferior direito acima da recarga e da aparência.~Os quadros de grupo oferecem a opção global de lançar feitiços no aliado sob o cursor com os atalhos existentes.~Os retratos usam 3D fora de combate e 2D em combate. Se o modelo estiver indisponível, é usado o retrato 2D da unidade.~Adicionados grupos do Masque para ícones de monitoramento, auras e feitiços em lançamento.~O ícone fica oculto para mascotes felizes, amarelo para satisfeitos e vermelho para infelizes.~Alt e clique direito no modelo de um jogador aliado abrem o menu de contexto.~O rastreamento de benefícios ausentes foi renomeado na interface chinesa.~Melhoradas as cores de classe do alvo do alvo em instâncias quando os dados de classe são protegidos.",
    "Минимальный режим использует цвета ресурсов стандартного режима.~Вне боя предметы можно добавлять из сумок, заменять, переставлять и удалять перетаскиванием на пустое место.~Левый щелчок применяет временное усиление к оружию в правой руке, правый — к оружию в левой.~Эффекты группы остаются видимыми в бою и сохраняют порядок. От двух зарядов число видно справа внизу поверх затемнения и оформления.~В рамках группы можно включить глобальное применение заклинаний на союзника под курсором существующими клавишами.~При включении 3D-портретов они отображаются вне боя, а в бою используются 2D-портреты. Если модель недоступна, отображается 2D-портрет нужной цели.~Добавлены группы Masque для значков отслеживания, аур и произносимых заклинаний.~У счастливых питомцев значок скрыт, у довольных он жёлтый, у несчастных — красный.~Alt и правый щелчок по модели дружественного игрока открывают контекстное меню.~В китайском интерфейсе переименовано отслеживание отсутствующих усилений.~Улучшены цвета классов на полосе здоровья цели цели в подземельях при защищённых данных класса.",
    "미니멀 모드의 자원 색상이 표준 모드와 동일해졌습니다.~비전투 중 가방에서 아이템을 끌어 추가하거나 교체하고, 슬롯 간 이동으로 정렬하거나 빈 공간에 놓아 제거할 수 있습니다.~임시 무기 강화는 왼쪽 클릭 시 주 무기, 오른쪽 클릭 시 보조 무기에 적용됩니다.~파티 강화 및 약화 효과가 전투 중에도 표시되며 정렬이 유지됩니다. 2중첩부터 오른쪽 아래에서 재사용 대기시간과 스킨 위에 숫자를 표시합니다.~파티 프레임에서 기존 단축키로 마우스오버 시전을 하는 게임 전역 옵션을 켤 수 있습니다.~3D 초상화 사용 시 비전투 중에는 3D, 전투 중에는 2D로 표시합니다. 모델을 불러올 수 없으면 해당 유닛의 2D 초상화를 표시합니다.~추적 아이콘, 유닛 오라, 시전 아이콘에 Masque 그룹을 추가했습니다.~행복한 소환수의 만족도 아이콘은 숨기고, 만족은 노란색, 불만은 빨간색으로 표시합니다.~아군 플레이어 모델을 Alt와 함께 오른쪽 클릭하면 메뉴가 열립니다.~중국어 UI에서 누락된 강화 효과 추적의 이름을 변경했습니다.~인스턴스에서 보호된 직업 데이터가 제공될 때 대상의 대상 생명력 바 직업 색상을 개선했습니다.",
},"|")},
{1001,"2026/11/23",table.concat({
    "Added Minimal mode with a live preview for each mode. New installs start in Standard mode. Switching to Minimal mode for the first time uses the Forever player-frame and unlocked movement presets.~Standard and Minimal mode save layouts and reset defaults separately. Full configuration sharing includes both modes.~The Minimal player frame includes health, power and a third resource bar, with adjustable sizes and styles, separate health text controls, and power colors that follow the active resource.~Minimal mode adds native right-click menus on the bars and connects guide lines to the health bar.~The Minimal frame can shake on player or target health changes. Below 30% health, a red warning pulses beneath the health fill.~Fixed combat target switching in Minimal mode, including restoring health and power text when a target is acquired with Hide Without Target enabled.~Fixed party frames staying hidden until combat ended when joining a party in combat.~Class Skill Tracking shows spell uses, charges, and linked buff or debuff stacks above the icons, including skills imported from Blizzard’s Cooldown Manager on Forever.~Voice Enhancement adds race- and gender-based attack sounds and 5,400 Chinese and English dialogue lines across 30 voices. Each of the six triggers has adjustable odds, an audio channel, and a preview. Choose a dialogue language and voice per character or use random voices.~Alt-clicking a character model now sends a party invite on mouse-down. Fixed the add-on launcher shortcut for DungeonsForever.~Fixed target-of-target class colors in instances. The Other tab scrolls to Configuration Sharing, and exports work with saved combat alerts, mouse shortcuts, and voice settings.~Removed camera smoothing and restored camera sensitivity settings left by earlier builds.",
    "新增极简模式，模式页实时预览两种布局。首次登录默认进入标准模式，首次切换到极简模式时采用无限服的玩家框体与解锁移动预设。~标准和极简模式独立保存布局与恢复默认预设，整套配置分享覆盖两种模式。~极简玩家框体包含生命、能量和第三资源条，支持调整尺寸与样式，单独控制生命文字，能量颜色随当前资源变化。~极简生命和能量条支持原生右键菜单，辅助线连接生命条。~极简玩家框体可在玩家或目标血量变化时震动，生命低于 30% 时，生命填充下方的红色警示层会呼吸闪烁。~修复极简模式战斗中切换目标报错，以及开启无目标隐藏后选中目标时生命和能量文字未恢复的问题。~修复战斗中入队后小队框体要等脱战才显示的问题。~职业技能监控在图标上方显示法术使用次数、充能和关联 Buff／Debuff 的层数，无限服从暴雪冷却管理器导入的技能也适用。~人声增强加入按种族与性别区分的攻击发力音效，以及 30 种音色的 5,400 条中英文对白。六类触发可分别调节概率、播放频道并试听，可按角色选择对白语言和音色，也可随机播放。~Alt＋左键点角色模型时，按下鼠标即发送组队邀请。修复插件启动器打开 DungeonsForever 的命令冲突。~修复副本内目标的目标职业着色。「其他」页可滚动至配置分享，修复保存战斗提示、鼠标快捷键及人声设置后导出异常。~移除镜头平滑，并恢复旧版本可能遗留的转镜灵敏度设置。",
    "新增極簡模式，模式頁即時預覽兩種配置。首次登入使用標準模式，首次切換至極簡模式時套用無限服的玩家框架與解鎖移動配置。~標準和極簡模式分別儲存配置及重設預設值，完整配置分享包含兩種模式。~極簡玩家框架包含生命、能量及第三資源條，支援調整大小與樣式、獨立控制生命文字，能量顏色隨資源變化。~極簡生命與能量條支援原生右鍵選單，輔助線連接生命條。~玩家或目標生命值變化時，極簡框架可震動。生命低於 30% 時，填色下方會顯示紅色呼吸警示。~修正戰鬥中切換目標的錯誤，以及啟用無目標隱藏後選取目標時生命與能量文字未恢復的問題。~修正戰鬥中加入隊伍後，小隊框架要等離開戰鬥才顯示的問題。~職業技能監控在圖示上方顯示可施放次數、充能與關聯增減益層數，無限服從暴雪冷卻管理器匯入的技能也適用。~人聲增強加入依種族及性別區分的攻擊聲，以及 30 種聲線的 5,400 段中英對白。六類觸發可各自調整機率、音軌及試聽，並可依角色選擇語言和聲線或隨機播放。~Alt＋左鍵按下角色模型即可發送組隊邀請，並修正啟動器開啟 DungeonsForever 的指令衝突。~修正副本中目標的目標職業色。其他頁可捲動至配置分享，並修正儲存戰鬥提示、滑鼠快捷鍵及人聲設定後的匯出問題。~移除鏡頭平滑，並恢復舊版可能留下的鏡頭轉動靈敏度設定。",
    "Der Minimalmodus bietet eine Live-Vorschau für beide Modi. Neuinstallationen starten im Standardmodus. Beim ersten Wechsel in den Minimalmodus gelten der Spielerrahmen und die Anordnung aus Forever.~Standard- und Minimalmodus speichern Layouts und Rücksetzvorgaben getrennt. Der vollständige Export enthält beide Modi.~Der Minimalrahmen zeigt angepasste Gesundheits-, Energie- und dritte Ressourcenleisten, separate Gesundheitstexte und ressourcenabhängige Farben.~Gesundheits- und Energieleisten bieten native Kontextmenüs. Hilfslinien schließen an der Gesundheitsleiste an.~Der Minimalrahmen kann bei Gesundheitsänderungen des Spielers oder Ziels zittern. Unter 30 % pulsiert eine rote Warnung unter der Füllung.~Fehler beim Zielwechsel im Kampf und beim Wiedereinblenden von Gesundheits- und Energietexten nach dem Auswählen eines Ziels behoben.~Gruppenrahmen erscheinen jetzt auch beim Gruppenbeitritt im Kampf.~Klassenfähigkeiten zeigen Anwendungen, Aufladungen und zugehörige Stapeleffekte über den Symbolen, auch bei Importen aus Blizzards Abklingzeitmanager auf Forever.~Stimmen bieten Angriffslaute nach Volk und Geschlecht sowie 5.400 chinesische und englische Dialogzeilen mit 30 Stimmen. Sechs Auslöser bieten eigene Chancen, Audiokanäle und Vorschauen. Sprache und Stimme sind pro Charakter wählbar, auch zufällig.~Alt-Linksklick auf ein Charaktermodell lädt beim Drücken ein. Der Start von DungeonsForever wurde korrigiert.~Klassenfarben des Ziel-des-Ziels in Instanzen korrigiert. Unter Sonstiges lässt sich bis zum Konfigurationsexport scrollen. Der Export akzeptiert gespeicherte Kampf-, Maus- und Stimmeinstellungen.~Kameraglättung entfernt und zuvor geänderte Kameraempfindlichkeit wiederhergestellt.",
    "Le mode minimal propose un aperçu en direct des deux modes. Les nouvelles installations démarrent en mode standard. Le premier passage en mode minimal utilise le cadre joueur et le placement de Forever.~Les modes standard et minimal enregistrent séparément leur disposition et leurs valeurs de réinitialisation. Le partage complet inclut les deux.~Le cadre minimal affiche la santé, l’énergie et une troisième ressource. Taille, style et textes de santé sont réglables, et la couleur suit la ressource active.~Les barres de santé et d’énergie ont leur menu contextuel natif. Les repères se raccordent à la barre de santé.~Le cadre minimal peut trembler lorsque la santé du joueur ou de la cible change. Sous 30 %, une alerte rouge pulse sous le remplissage.~Correction des erreurs au changement de cible en combat et du retour des textes de santé et d’énergie quand une cible est acquise.~Les cadres de groupe apparaissent désormais lors d’une arrivée dans un groupe en combat.~Le suivi des techniques affiche utilisations, charges et cumuls des effets associés au-dessus des icônes, y compris les imports de Blizzard sur Forever.~Les voix ajoutent des cris d’attaque par race et genre et 5 400 répliques chinoises et anglaises avec 30 voix. Six déclencheurs ont leurs propres probabilités, canaux et aperçus. Langue et voix sont réglables par personnage, avec choix aléatoire.~Alt-clic gauche sur un modèle invite dès l’appui. Le lancement de DungeonsForever a été corrigé.~Correction des couleurs de classe de la cible de la cible en instance. L’onglet Autres défile jusqu’au partage, qui accepte les réglages de combat, de souris et de voix enregistrés.~Suppression du lissage de caméra et restauration de la sensibilité précédente.",
    "El modo minimalista ofrece una vista previa en vivo de ambos modos. Las instalaciones nuevas empiezan en modo estándar. El primer cambio al modo minimalista usa el marco de jugador y el diseño de Forever.~Los modos estándar y minimalista guardan por separado el diseño y los ajustes de restablecimiento. La configuración completa incluye ambos.~El marco minimalista incluye salud, energía y un tercer recurso con tamaño y estilo ajustables, textos de salud independientes y colores según el recurso.~Las barras de salud y energía tienen menús contextuales nativos. Las guías se conectan a la barra de salud.~El marco puede temblar con cambios de salud del jugador o del objetivo. Por debajo del 30 %, pulsa una alerta roja bajo el relleno.~Se corrigieron los errores al cambiar de objetivo en combate y la reaparición del texto de salud y energía al seleccionar un objetivo.~Los marcos de grupo aparecen al incorporarse a un grupo durante el combate.~El seguimiento de clases muestra usos, cargas y acumulaciones de beneficios y perjuicios sobre los iconos, incluidos los importados de Blizzard en Forever.~Voces mejoradas añade sonidos de ataque por raza y género y 5400 frases en chino e inglés con 30 voces. Cada uno de los seis activadores tiene probabilidad, canal y vista previa. El idioma y la voz se pueden elegir por personaje, con opción aleatoria.~Alt + clic izquierdo sobre un modelo invita al pulsar. Se corrigió el acceso a DungeonsForever desde el lanzador.~Se corrigieron los colores de clase del objetivo del objetivo en instancias. La pestaña Otros permite desplazarse al apartado de compartir y exportar los ajustes guardados de combate, ratón y voz.~Se eliminó el suavizado de cámara y se restauró la sensibilidad anterior.",
    "La modalità minimale offre anteprime in tempo reale di entrambe le modalità. Le nuove installazioni partono in modalità standard. Il primo passaggio alla modalità minimale usa il riquadro del personaggio e le posizioni di Forever.~Le modalità standard e minimale salvano separatamente disposizioni e valori di ripristino. L’esportazione completa le include entrambe.~Il riquadro minimale mostra salute, energia e una terza risorsa, con dimensioni e stili regolabili, testi della salute separati e colori della risorsa attiva.~Le barre di salute ed energia hanno menu contestuali nativi. Le linee guida si collegano alla barra della salute.~Il riquadro può tremare quando cambia la salute del giocatore o del bersaglio. Sotto il 30 % pulsa un avviso rosso sotto il riempimento.~Corretti gli errori nel cambio di bersaglio in combattimento e il ripristino dei testi di salute ed energia quando si acquisisce un bersaglio.~I riquadri del gruppo compaiono quando ci si unisce durante il combattimento.~Il monitor delle abilità mostra utilizzi, cariche e accumuli degli effetti associati sopra le icone, anche per gli import da Blizzard su Forever.~Le voci aggiungono suoni d’attacco per razza e genere e 5.400 battute in cinese e inglese con 30 voci. Sei trigger hanno probabilità, canale e anteprima propri. Lingua e voce sono selezionabili per personaggio, anche in modo casuale.~Alt + clic sinistro su un modello invita alla pressione. Corretto l’avvio di DungeonsForever.~Corretti i colori di classe del bersaglio del bersaglio nelle istanze. In Altro si può scorrere fino alla condivisione ed esportare le impostazioni salvate di combattimento, mouse e voce.~Rimossa la fluidificazione della visuale e ripristinata la sensibilità precedente.",
    "O modo minimalista tem prévias ao vivo dos dois modos. Novas instalações começam no modo padrão. A primeira troca para o modo minimalista usa o quadro do jogador e as posições de Forever.~Os modos padrão e minimalista salvam separadamente os layouts e os padrões de restauração. O compartilhamento completo inclui ambos.~O quadro minimalista tem barras de vida, energia e um terceiro recurso, com tamanho e estilo ajustáveis, textos de vida independentes e cores do recurso ativo.~As barras de vida e energia têm menus de contexto nativos. As guias se conectam à barra de vida.~O quadro pode tremer quando a vida do jogador ou alvo muda. Abaixo de 30%, um alerta vermelho pulsa sob o preenchimento.~Corrigida a troca de alvo em combate e o retorno dos textos de vida e energia ao selecionar um alvo.~Os quadros do grupo aparecem ao entrar em um grupo em combate.~O monitor de habilidades mostra usos, cargas e acúmulos dos efeitos vinculados acima dos ícones, inclusive os importados da Blizzard em Forever.~As vozes adicionam sons de ataque por raça e gênero e 5.400 falas em chinês e inglês de 30 vozes. Os seis gatilhos têm chances, canais e prévias próprios. Idioma e voz são configuráveis por personagem, com opção aleatória.~Alt + clique esquerdo em um modelo envia convite ao pressionar. Corrigido o acesso a DungeonsForever pelo inicializador.~Corrigidas as cores de classe do alvo do alvo em instâncias. A aba Outros rola até o compartilhamento e exporta ajustes salvos de combate, mouse e voz.~A suavização da câmera foi removida e a sensibilidade anterior, restaurada.",
    "В минимальном режиме доступен предпросмотр обоих режимов. При новой установке включён обычный режим. При первом переключении в минимальный режим используются рамка игрока и расположение из Forever.~Обычный и минимальный режимы отдельно хранят раскладки и настройки сброса. Полный экспорт включает оба режима.~В минимальной рамке есть полосы здоровья, энергии и третьего ресурса, настройки размера и оформления, отдельные тексты здоровья и цвет текущего ресурса.~Полосы здоровья и энергии поддерживают стандартное контекстное меню. Направляющие соединяются с полосой здоровья.~Рамка может дрожать при изменении здоровья игрока или цели. Ниже 30 % под заполнением пульсирует красное предупреждение.~Исправлены ошибки при смене цели в бою и восстановление текста здоровья и энергии при выборе цели.~Рамки группы появляются при вступлении в группу во время боя.~Над значками классовых способностей отображаются применения, заряды и стаки связанных эффектов, включая импорт из Blizzard в Forever.~Добавлены звуки атак по расе и полу и 5 400 китайских и английских реплик для 30 голосов. Для шести событий можно настроить вероятность, канал и прослушать пример. Голос и язык выбираются для каждого персонажа, в том числе случайно.~Alt + левая кнопка на модели отправляет приглашение при нажатии. Исправлен запуск DungeonsForever.~Исправлены цвета класса цели цели в подземельях. Вкладка «Прочее» прокручивается до экспорта, который учитывает сохранённые настройки боя, мыши и голоса.~Сглаживание камеры удалено, прежняя чувствительность восстановлена.",
    "최소 모드와 두 모드의 실시간 미리 보기가 추가되었습니다. 처음 로그인하면 표준 모드로 시작하며, 처음 최소 모드로 전환할 때 Forever의 플레이어 프레임과 이동 배치를 사용합니다.~표준 모드와 최소 모드는 배치와 초기화 기본값을 따로 저장하며, 전체 설정 공유는 두 모드를 포함합니다.~최소 플레이어 프레임에 생명력, 자원 및 세 번째 자원 바가 표시됩니다. 크기와 스타일, 생명력 텍스트를 조절할 수 있으며 자원에 따라 색상이 바뀝니다.~생명력과 자원 바에서 기본 우클릭 메뉴를 열 수 있습니다. 보조선은 생명력 바에 연결됩니다.~플레이어나 대상의 생명력이 바뀔 때 프레임이 흔들릴 수 있습니다. 30% 미만에서는 채움 아래에 빨간 경고가 점멸합니다.~전투 중 대상 전환 오류와 대상 선택 시 생명력 및 자원 텍스트가 복원되지 않던 문제를 수정했습니다.~전투 중 파티에 합류해도 파티 프레임이 바로 표시됩니다.~직업 기술 아이콘 위에 사용 가능 횟수, 충전 및 연결된 강화·약화 효과 중첩이 표시됩니다. Forever에서 블리자드 관리자로부터 가져온 기술도 적용됩니다.~음성 강화에 종족과 성별에 따른 공격음과 음성 30종의 중국어·영어 대사 5,400개를 추가했습니다. 여섯 조건에 확률, 채널, 미리 듣기가 제공되며 캐릭터별로 언어와 음성을 선택하거나 무작위로 재생할 수 있습니다.~캐릭터 모델에서 Alt+왼쪽 버튼을 누르면 즉시 파티 초대를 보냅니다. 실행기의 DungeonsForever 열기 문제를 수정했습니다.~인스턴스의 대상의 대상 직업 색을 수정했습니다. 기타 탭을 설정 공유까지 스크롤할 수 있고, 저장한 전투 알림, 마우스 단축키 및 음성 설정을 내보낼 수 있습니다.~카메라 부드럽게 움직이기를 제거하고 이전 감도를 복원했습니다.",
},"|")},
{950,"2026/11/20",table.concat({
    "Player, target, and party health bars now show remaining damage absorption in white at 80% opacity. Party shields sit above the health fill and below the frame artwork.~Drag chat and utility icons to reorder them in the preview, or toggle each icon individually.~The add-on launcher now opens the native Keybindings page. The MangUI category has separate bindings for settings and the launcher.~Added a default-on option to hide the current target’s tooltip during combat, including in dungeons. Existing opt-outs are preserved.~Fixed class colors for player targets of targets in instances.~Updated the community button with a rose-pink heart, gold ring, and animated hearts. Its popup follows the selected language.~Filled in missing system and launcher translations and fixed Korean glyphs in add-on tooltips.~Centered the icon and label on the Unlock movement button.",
    "玩家、目标和小队生命条以 80% 不透明度的白色显示剩余伤害吸收量。小队护盾位于生命条填充上方、外框贴图下方。~聊天与功能图标支持在预览中拖动排序，并可逐个开关。~插件入口可直达游戏原生快捷键页面，MangUI 分类下可分别绑定打开设置和插件入口。~新增默认开启的「战斗中隐藏当前目标的鼠标悬浮提示」，支持地下城，保留玩家已保存的关闭选择。~修复副本内「目标的目标」为玩家时的职业着色。~社区按钮采用玫粉色心形与金环，并加入心形动画。弹窗跟随所选语言。~补齐系统设置和插件入口的翻译，修复插件说明提示框中的韩文方块。~将「解锁移动模式」按钮的图标和文字整体居中。",
    "玩家、目標和小隊生命條以 80% 不透明度的白色顯示剩餘傷害吸收量。小隊護盾位於生命條填色上方及外框下方。~可在預覽中拖曳聊天與功能圖示排序，並逐一開關。~插件入口可開啟遊戲原生快捷鍵頁面，MangUI 分類可分別綁定設定與插件入口。~預設在戰鬥中隱藏目前目標的提示，地城也適用，保留已儲存的關閉選擇。~修正副本內目標的目標為玩家時的職業色彩。~社群按鈕採用玫粉色愛心、金環和愛心動畫，彈窗跟隨所選語言。~補齊系統與插件入口翻譯，修正插件提示框的韓文字形。~將解鎖移動按鈕的圖示及文字整體置中。",
    "Spieler-, Ziel- und Gruppenleisten zeigen verbleibende Absorption weiß mit 80 % Deckkraft. Gruppenschilde liegen zwischen Füllung und Rahmen.~Chat- und Funktionssymbole lassen sich in der Vorschau verschieben und einzeln ein- oder ausschalten.~Der Addon-Starter öffnet die native Tastenbelegung mit separaten MangUI-Belegungen für Einstellungen und Starter.~Der Tooltip des aktuellen Ziels wird im Kampf standardmäßig ausgeblendet, auch in Dungeons. Gespeicherte Ausnahmen bleiben erhalten.~Klassenfarben für Spieler als Ziel des Ziels in Instanzen korrigiert.~Die Community-Schaltfläche zeigt ein rosa Herz, einen Goldring und Herzanimationen. Das Popup folgt der gewählten Sprache.~Fehlende System- und Starterübersetzungen sowie koreanische Schriftzeichen in Addon-Tooltips korrigiert.~Symbol und Text der Schaltfläche zum Entsperren der Verschiebung zentriert.",
    "Les barres du joueur, de la cible et du groupe affichent l’absorption restante en blanc à 80 % d’opacité. Les boucliers du groupe restent sous le cadre et au-dessus du remplissage.~Les icônes de discussion et d’outils peuvent être réordonnées dans l’aperçu et activées individuellement.~Le lanceur ouvre les raccourcis natifs. La catégorie MangUI sépare les raccourcis des réglages et du lanceur.~En combat, l’infobulle de la cible est masquée par défaut, même en donjon. Les choix de désactivation sont conservés.~Correction des couleurs de classe pour les joueurs affichés comme cible de la cible en instance.~Le bouton communautaire affiche un cœur rose, un anneau doré et des animations. La fenêtre suit la langue choisie.~Traductions système et lanceur complétées, et caractères coréens corrigés dans les infobulles des extensions.~Icône et texte du bouton de déverrouillage du déplacement centrés.",
    "Las barras del jugador, objetivo y grupo muestran la absorción restante en blanco al 80 % de opacidad. Los escudos del grupo quedan entre el relleno y el marco.~Los iconos de chat y herramientas se pueden reordenar en la vista previa y activar por separado.~El lanzador abre los atajos nativos. La categoría MangUI ofrece atajos separados para los ajustes y el lanzador.~La descripción del objetivo actual se oculta por defecto durante el combate, incluso en mazmorras. Se conservan las preferencias de desactivación.~Se corrigieron los colores de clase de jugadores en el objetivo del objetivo dentro de instancias.~El botón de comunidad incorpora un corazón rosa, un aro dorado y corazones animados. La ventana usa el idioma seleccionado.~Se completaron las traducciones del sistema y del lanzador y se corrigieron los caracteres coreanos en las descripciones de addons.~Se centraron el icono y el texto del botón para desbloquear el movimiento.",
    "Le barre di giocatore, bersaglio e gruppo mostrano l’assorbimento residuo in bianco all’80% di opacità. Gli scudi del gruppo sono tra il riempimento e la cornice.~Le icone di chat e strumenti si possono riordinare nell’anteprima e attivare singolarmente.~Il pannello degli addon apre i tasti rapidi di gioco. La categoria MangUI offre comandi distinti per impostazioni e pannello.~In combattimento il riquadro del bersaglio attuale è nascosto per impostazione predefinita, anche nelle spedizioni. Le disattivazioni salvate restano valide.~Corretti i colori di classe per i giocatori mostrati come bersaglio del bersaglio nelle istanze.~Il pulsante della comunità ha un cuore rosa, un anello dorato e cuori animati. Il popup segue la lingua scelta.~Completate le traduzioni di sistema e del pannello e corretti i caratteri coreani nei riquadri degli addon.~Icona e testo del pulsante di sblocco del movimento sono centrati.",
    "As barras do jogador, alvo e grupo exibem a absorção restante em branco com 80% de opacidade. Os escudos do grupo ficam entre o preenchimento e a moldura.~Os ícones de bate-papo e utilitários podem ser reordenados na prévia e ativados individualmente.~O inicializador abre os atalhos nativos. A categoria MangUI tem atalhos separados para configurações e inicializador.~A dica do alvo atual é ocultada por padrão em combate, inclusive em masmorras. As desativações salvas são mantidas.~Corrigidas as cores de classe dos jogadores exibidos como alvo do alvo em instâncias.~O botão da comunidade tem coração rosa, aro dourado e corações animados. A janela segue o idioma escolhido.~Completadas as traduções do sistema e do inicializador e corrigidos os caracteres coreanos nas dicas dos addons.~Centralizados o ícone e o texto do botão para desbloquear a movimentação.",
    "Полосы здоровья игрока, цели и группы показывают остаток поглощения белым цветом с непрозрачностью 80%. Щит группы расположен над заполнением и под рамкой.~Значки чата и инструментов можно перетаскивать в предпросмотре и включать по отдельности.~Панель аддонов открывает игровую настройку клавиш. В разделе MangUI можно отдельно назначить клавиши для настроек и панели.~Подсказка текущей цели по умолчанию скрывается в бою, в том числе в подземельях. Сохранённый выбор отключения сохраняется.~Исправлены цвета классов игроков, отображаемых как цель цели в подземельях и других инстансах.~Кнопка сообщества получила розовое сердце, золотое кольцо и анимацию. Окно использует выбранный язык.~Дополнены переводы системы и панели аддонов, исправлены корейские символы в подсказках.~Значок и текст кнопки разблокировки перемещения выровнены по центру.",
    "플레이어, 대상, 파티의 생명력 바에 남은 피해 흡수량을 불투명도 80%의 흰색으로 표시합니다. 파티 보호막은 생명력 채움 위, 테두리 아래에 표시됩니다.~미리 보기에서 채팅 및 도구 아이콘을 끌어 순서를 바꾸고 개별적으로 켜고 끌 수 있습니다.~애드온 실행기에서 게임의 단축키 설정을 열 수 있으며, MangUI 분류에서 설정과 실행기 열기를 따로 지정할 수 있습니다.~던전을 포함해 전투 중 현재 대상의 툴팁을 기본으로 숨깁니다. 기존에 끈 설정은 유지됩니다.~인스턴스에서 대상의 대상이 플레이어일 때 직업 색상이 잘못 표시되는 문제를 수정했습니다.~커뮤니티 버튼에 분홍색 하트, 금색 테두리, 하트 애니메이션을 적용했습니다. 팝업은 선택한 언어를 따릅니다.~시스템과 실행기의 번역을 보완하고 애드온 툴팁의 한글 글꼴 문제를 수정했습니다.~이동 잠금 해제 버튼의 아이콘과 문구를 가운데에 배치했습니다.",
},"|")},
{927,"2026/11/19",table.concat({
    "Added a Shake Effect toggle for the player and target main frames, enabled by default.~On Forever, right-click the Professions icon to open Legacy. Left-click still opens Professions.~Added an optional group drag for central frames and monitors, including distance and threat tracking.~Added a bouncing arrow and a dismiss button to help players find the add-on launcher.~On Forever, Druid and Rogue combo points now use 2D Golden Seal effects to address low-scale screen flashing. Points 2 and 4 are smaller. The diamond glow pulses and scales smoothly, and new points emit an expanding ring.",
    "玩家与目标主框体新增「震动效果」开关，默认开启。~无限服系统菜单的专业图标支持右键打开传承，左键打开专业。~解锁移动模式新增「中间监控区整体移动」，可同时拖动中央框体与监控，包括距离和仇恨监控。~插件入口加入上下浮动的指引箭头，并提供关闭按钮。~无限服德鲁伊和潜行者的连击点改用二维「金色圣印」特效，以解决低缩放下的闪屏。第 2、4 点较小，菱形光圈平滑呼吸伸缩，获得新点时播放外扩金环。",
    "玩家與目標主框體新增「震動效果」開關，預設開啟。~無限服專業圖示右鍵開啟傳承，左鍵開啟專業。~解鎖移動模式可整組拖動中央框體與監控，包括距離與仇恨。~插件入口新增浮動指引箭頭及關閉按鈕。~無限服德魯伊與盜賊的連擊點改用二維金色聖印，以改善低縮放時的閃屏。第 2、4 點較小，菱形光環循環伸縮，新點亮時金環向外擴散。",
    "Der Schütteleffekt für Spieler- und Zielfenster ist optional und standardmäßig aktiv.~Auf Forever öffnet Rechtsklick auf das Berufssymbol das Vermächtnis, Linksklick die Berufe.~Zentrale Fenster und Anzeigen für Entfernung und Bedrohung lassen sich gemeinsam verschieben.~Ein bewegter, ausblendbarer Pfeil weist auf den Add-on-Starter hin.~Druiden und Schurken auf Forever erhalten zweidimensionale goldene Siegel gegen Bildschirmblitze bei kleiner Skalierung. Punkte 2 und 4 sind kleiner. Der rautenförmige Schein pulsiert und neue Punkte strahlen einen Ring aus.",
    "Ajout d’une option de secousse pour les cadres principaux du joueur et de la cible, activée par défaut.~Sur Forever, un clic droit sur l’icône des métiers ouvre l’Héritage, et un clic gauche ouvre les métiers.~Les cadres et suivis centraux peuvent être déplacés ensemble, y compris la distance et la menace.~Une flèche animée et masquable indique le lanceur d’extensions.~Sur Forever, les points de combo des druides et voleurs utilisent des sceaux dorés en 2D pour réduire les flashs à petite échelle. Les points 2 et 4 sont plus petits. Le losange pulse et chaque nouveau point émet un anneau.",
    "Se añadió una opción de sacudida para los marcos de jugador y objetivo, activada por defecto.~En Forever, el clic derecho en Profesiones abre Legado y el izquierdo abre Profesiones.~Los marcos e indicadores centrales se pueden mover en grupo, incluidos distancia y amenaza.~Una flecha animada que puedes cerrar indica el acceso a los addons.~En Forever, los puntos de combo de druidas y pícaros usan sellos dorados 2D para evitar destellos a escala baja. Los puntos 2 y 4 son más pequeños. El rombo pulsa y los nuevos puntos emiten un anillo.",
    "L’opzione per la vibrazione dei riquadri di giocatore e bersaglio è attiva per impostazione predefinita.~Su Forever, il clic destro sull’icona delle professioni apre l’Eredità, quello sinistro apre le professioni.~Riquadri e indicatori centrali si possono spostare insieme, inclusi distanza e minaccia.~Una freccia animata e chiudibile indica il menu degli addon.~Su Forever, i punti combo di druidi e ladri usano sigilli dorati 2D per ridurre i lampi a scala ridotta. I punti 2 e 4 sono più piccoli. Il rombo pulsa e ogni nuovo punto emette un anello.",
    "A opção de tremor nos quadros de jogador e alvo vem ativada por padrão.~No Forever, o clique direito em Profissões abre o Legado e o esquerdo abre as profissões.~Os quadros e monitores centrais podem ser movidos juntos, incluindo distância e ameaça.~Uma seta animada que pode ser dispensada indica o lançador de addons.~No Forever, pontos de combo de druidas e ladinos usam selos dourados 2D contra flashes em escala baixa. Os pontos 2 e 4 são menores. O losango pulsa e cada novo ponto emite um anel.",
    "Добавлен включённый по умолчанию эффект дрожания рамок игрока и цели.~На Forever правая кнопка на значке профессий открывает наследие, левая открывает профессии.~Центральные рамки и индикаторы расстояния и угрозы можно перемещать вместе.~Анимированную стрелку над меню дополнений можно закрыть.~На Forever очки серии друидов и разбойников используют двумерные золотые печати для устранения вспышек при малом масштабе. Очки 2 и 4 меньше остальных. Ромб пульсирует, а новое очко выпускает кольцо.",
    "플레이어와 대상 프레임에 기본 활성화된 흔들림 효과 설정을 추가했습니다.~Forever에서 전문 기술 아이콘을 우클릭하면 유산, 좌클릭하면 전문 기술이 열립니다.~거리와 위협 수준을 포함한 중앙 프레임과 추적 항목을 한꺼번에 이동할 수 있습니다.~애드온 목록을 알려주는 움직이는 화살표와 닫기 버튼을 추가했습니다.~Forever의 드루이드와 도적 연계 점수에 작은 배율에서 발생하는 화면 번쩍임을 줄이기 위한 2D 황금 인장을 적용했습니다. 2번과 4번은 작게 표시되며 마름모 광륜이 부드럽게 커졌다 작아집니다. 새 점수를 얻으면 금빛 고리가 퍼집니다.",
},"|")},
{904,"2026/11/17",table.concat({
    "Alt-click a character name in chat to invite them without opening a whisper.~Player and target health bars show damage trails and healing highlights. Boss encounters keep these effects on the player bar only.~Target health changes shake the main frames outside boss encounters. The center portrait follows with a short delay and a more pronounced rebound.~Party health bars show incoming heals. Target-of-target health bars retain their original color when no class color is available.~The wrench opens a categorized, searchable list of loaded add-ons and links to their settings. It includes localized descriptions, slash commands and author tips when provided by MangUITools.~The community button shows Douyin on Chinese clients and Discord elsewhere. The Chinese popup has copyable KOOK, Douyin and Afdian links, and the button can be hidden in settings.~The settings window can estimate MangUI CPU usage while open, even with system CPU profiling disabled.~On Forever, Class Skill Tracking can open the Blizzard Cooldown Manager directly when available.~The settings window now includes a localized release history.",
    "按住 Alt 左键点击聊天中的角色名即可邀请组队，不会弹出密语输入框。~玩家与目标血条新增掉血残影和回血高光，首领战只在玩家血条保留这两种效果。~非首领战中，目标血量变化会带动主框体震动；中央头像稍有滞后，并有更明显的回弹。~小队血条显示预计治疗量；无法识别职业时，目标的目标血条沿用原有颜色。~金环扳手可打开已加载的主插件列表，支持分类、搜索和打开设置，并显示多语言简介、打开命令及 MangUITools 提供的作者提示。~中文客户端的社区按钮显示抖音，其他客户端显示 Discord。中文弹窗提供可复制的 KOOK、抖音直播和爱发电链接，按钮可在设置中关闭。~设置窗口打开时可显示 MangUI 的 CPU 用量，即使关闭系统 CPU 记录也可查看估算值。~无限服职业技能监控可在官方接口可用时直接打开暴雪冷却管理器。~设置窗口新增多语言更新日志，可查看历次发布内容。",
    "按住 Alt 並以左鍵點擊聊天中的角色名稱即可邀請組隊，不會開啟密語輸入框。~玩家與目標血條新增掉血殘影和回血高光，首領戰只保留玩家血條的效果。~非首領戰中，目標血量變動會帶動主框體震動，中央頭像略為延後並明顯回彈。~小隊血條顯示預計治療量，無法辨識職業時，目標的目標血條沿用原有色彩。~金環扳手可開啟已載入的主插件清單，支援分類、搜尋及開啟設定，並顯示多語簡介、指令及 MangUITools 提供的作者提示。~中文用戶端的社群按鈕顯示抖音，其他用戶端顯示 Discord。中文彈窗提供可複製的 KOOK、抖音直播和愛發電連結，按鈕可在設定中關閉。~設定視窗開啟時可顯示 MangUI 的 CPU 用量，即使關閉系統 CPU 記錄也能查看估算值。~無限服職業技能監控可在官方介面可用時直接開啟暴雪冷卻管理器。~設定視窗新增多語更新日誌，可查看歷次發行內容。",
    "Alt-Linksklick auf einen Charakternamen im Chat lädt ihn ein, ohne ein Flüsterfeld zu öffnen.~Lebensleisten von Spieler und Ziel zeigen Schadensspuren und Heilungseffekte. Bei Bosskämpfen bleiben die Effekte auf die Spielerleiste beschränkt.~Außerhalb von Bosskämpfen rütteln Änderungen der Ziellebenspunkte am Hauptfenster. Das mittlere Porträt folgt leicht verzögert und schwingt deutlicher nach.~Gruppenleisten zeigen eingehende Heilung. Die Lebensleiste des Zielziels behält ohne erkennbare Klasse ihre ursprüngliche Farbe.~Der Schraubenschlüssel öffnet eine durchsuchbare, kategorisierte Liste geladener Add-ons mit Einstellungen, mehrsprachigen Beschreibungen, Befehlen und Hinweisen aus MangUITools.~Die Community-Schaltfläche zeigt in chinesischen Clients Douyin, andernorts Discord. Das chinesische Fenster bietet kopierbare Links zu KOOK, Douyin und Afdian. Die Schaltfläche lässt sich ausblenden.~Bei geöffneten Einstellungen kann MangUI seine CPU-Nutzung auch ohne Systemprofilierung schätzen.~Auf Forever kann die Klassenfähigkeitsverfolgung den Blizzard-Abklingzeitmanager direkt öffnen, sofern verfügbar.~Die Einstellungen enthalten einen mehrsprachigen Versionsverlauf.",
    "Alt-clic gauche sur un nom dans le chat permet d’inviter le personnage sans ouvrir de champ de chuchotement.~Les barres de vie du joueur et de la cible affichent une traînée de dégâts et un effet de soin. Face aux boss, seule la barre du joueur conserve ces effets.~Hors combat de boss, les variations de vie de la cible font vibrer les cadres principaux. Le portrait central suit avec un léger retard et un rebond plus marqué.~Les barres de groupe affichent les soins à venir. La barre de la cible de la cible conserve sa couleur d’origine si la classe est inconnue.~La clé ouvre une liste des extensions chargées avec catégories, recherche, accès aux réglages, descriptions traduites, commandes et conseils de MangUITools.~Le bouton de communauté affiche Douyin sur les clients chinois et Discord ailleurs. Le panneau chinois propose des liens copiables vers KOOK, Douyin et Afdian. Le bouton peut être masqué.~La fenêtre de réglages peut estimer l’utilisation CPU de MangUI pendant qu’elle est ouverte, même si le profilage système est désactivé.~Sur Forever, le suivi des techniques de classe peut ouvrir directement le gestionnaire de temps de recharge de Blizzard lorsqu’il est disponible.~Les réglages comprennent un historique des versions en plusieurs langues.",
    "Alt-clic izquierdo en un nombre del chat invita al personaje sin abrir el cuadro de susurro.~Las barras de salud del jugador y del objetivo muestran rastros de daño y destellos de sanación. En combates contra jefes, los efectos se mantienen solo en la barra del jugador.~Fuera de combates contra jefes, los cambios de salud del objetivo sacuden los marcos principales. El retrato central los sigue con un ligero retraso y un rebote más visible.~Las barras del grupo muestran la sanación entrante. La barra del objetivo del objetivo conserva su color original si no se reconoce la clase.~La llave inglesa abre una lista de complementos cargados con categorías, búsqueda, acceso a sus ajustes, descripciones traducidas, comandos y consejos de MangUITools.~El botón de comunidad muestra Douyin en los clientes chinos y Discord en los demás. El panel chino ofrece enlaces copiables de KOOK, Douyin y Afdian. El botón se puede ocultar.~La ventana de ajustes puede estimar el uso de CPU de MangUI mientras está abierta, incluso con el perfilado del sistema desactivado.~En Forever, el seguimiento de facultades de clase puede abrir el gestor de reutilización de Blizzard si está disponible.~Los ajustes incluyen un historial de versiones en varios idiomas.",
    "Alt-clic sinistro su un nome in chat invita il personaggio senza aprire il campo dei sussurri.~Le barre della salute del giocatore e del bersaglio mostrano scie dei danni e bagliori delle cure. Durante gli scontri con i boss gli effetti restano solo sulla barra del giocatore.~Fuori dagli scontri con i boss, le variazioni di salute del bersaglio fanno oscillare i riquadri principali. Il ritratto centrale segue con un lieve ritardo e un rimbalzo più visibile.~Le barre del gruppo mostrano le cure in arrivo. La barra del bersaglio del bersaglio mantiene il colore originale se la classe è sconosciuta.~La chiave inglese apre l’elenco degli add-on caricati con categorie, ricerca, impostazioni, descrizioni tradotte, comandi e suggerimenti di MangUITools.~Il pulsante della community mostra Douyin sui client cinesi e Discord sugli altri. Il pannello cinese offre link copiabili per KOOK, Douyin e Afdian. Il pulsante può essere nascosto.~La finestra delle impostazioni aperta può stimare l’uso della CPU di MangUI anche con la profilazione di sistema disattivata.~Su Forever, il monitoraggio delle abilità di classe può aprire direttamente il gestore dei tempi di recupero di Blizzard quando disponibile.~Le impostazioni includono una cronologia delle versioni in più lingue.",
    "Alt-clique esquerdo em um nome no bate-papo convida o personagem sem abrir o campo de sussurro.~As barras de vida do jogador e do alvo mostram rastros de dano e brilhos de cura. Em lutas contra chefes, os efeitos ficam apenas na barra do jogador.~Fora de lutas contra chefes, mudanças na vida do alvo fazem os quadros principais tremerem. O retrato central acompanha com um pequeno atraso e um rebote mais visível.~As barras do grupo mostram a cura prevista. A barra do alvo do alvo mantém a cor original quando a classe não é identificada.~A chave inglesa abre a lista de addons carregados com categorias, pesquisa, acesso às configurações, descrições traduzidas, comandos e dicas do MangUITools.~O botão da comunidade mostra Douyin nos clientes chineses e Discord nos demais. O painel chinês oferece links copiáveis do KOOK, Douyin e Afdian. O botão pode ser ocultado.~A janela de configurações pode estimar o uso de CPU do MangUI enquanto estiver aberta, mesmo com o perfilamento do sistema desativado.~No Forever, o rastreamento de habilidades de classe pode abrir diretamente o gerenciador de recargas da Blizzard quando disponível.~As configurações incluem um histórico de versões em vários idiomas.",
    "Alt + щелчок левой кнопкой мыши по имени в чате приглашает персонажа в группу без открытия поля шёпота.~Полоски здоровья игрока и цели показывают следы урона и вспышки исцеления. В бою с боссом эффекты остаются только на полоске игрока.~Вне боёв с боссами изменения здоровья цели встряхивают основные рамки. Центральный портрет движется с небольшим запаздыванием и заметнее качается при остановке.~На полосках здоровья группы видно ожидаемое исцеление. Если класс неизвестен, полоска здоровья цели цели сохраняет исходный цвет.~Кнопка с ключом открывает список загруженных дополнений с категориями, поиском, доступом к настройкам, переведёнными описаниями, командами и подсказками из MangUITools.~Кнопка сообщества показывает Douyin в китайских клиентах и Discord в остальных. В китайской панели можно копировать ссылки на KOOK, Douyin и Afdian. Кнопку можно скрыть.~В открытом окне настроек можно увидеть оценку нагрузки MangUI на ЦП даже при отключённом системном профилировании.~В Forever отслеживание классовых способностей может напрямую открывать менеджер восстановления Blizzard, когда он доступен.~В настройках появилась многоязычная история версий.",
    "채팅에서 캐릭터 이름을 Alt+왼쪽 클릭하면 귓속말 입력창을 열지 않고 초대합니다.~플레이어와 대상 생명력 바에 피해 잔상과 치유 강조 효과가 표시됩니다. 우두머리 전투에서는 플레이어 바에만 적용됩니다.~우두머리 전투가 아닐 때 대상 생명력이 변하면 기본 프레임이 흔들립니다. 중앙 초상화는 조금 늦게 따라오며 더 뚜렷하게 반동합니다.~파티 생명력 바에 받을 치유량이 표시됩니다. 직업을 확인할 수 없으면 대상의 대상 생명력 바는 원래 색상을 유지합니다.~렌치 버튼에서 로드된 애드온을 분류하고 검색하며 설정을 열 수 있습니다. 번역된 설명, 명령어 및 MangUITools의 제작자 팁도 표시합니다.~중국어 클라이언트의 커뮤니티 버튼은 Douyin을, 그 외에는 Discord를 표시합니다. 중국어 팝업에서 KOOK, Douyin, Afdian 링크를 복사할 수 있으며 버튼을 숨길 수도 있습니다.~시스템 프로파일링을 꺼도 설정 창이 열린 동안 MangUI의 CPU 사용량을 추정할 수 있습니다.~Forever에서 직업 기술 추적이 사용 가능한 경우 블리자드 재사용 대기시간 관리자를 바로 열 수 있습니다.~설정에 다국어 업데이트 내역이 추가되었습니다.",
},"|")},
{861,"2026/11/16","Improved first-time Blizzard Essential Cooldown import on Forever.~Unconfigured characters keep waiting for the cooldown data at login and are marked as set up only after a successful import.|优化无限服职业技能监控首次同步。~未配置的角色登录后会等待冷却数据就绪，成功导入暴雪主要技能后才标记完成。|改善無限服首次冷卻匯入，等資料就緒後才標記完成。|Erstimport der Abklingzeiten auf Forever wartet auf verfügbare Daten.|Sur Forever, le premier import attend que les données de recharge soient prêtes.|En Forever, la primera importación espera a que estén disponibles los datos de reutilización.|Su Forever, la prima importazione attende i dati dei tempi di recupero.|Em Forever, a primeira importação aguarda os dados de recarga.|На Forever первый импорт ждёт готовности данных о восстановлении.|Forever의 첫 재사용 대기시간 가져오기는 데이터가 준비될 때까지 기다립니다."},
{860,"2026/11/16","Added an option to keep the combat entry alert visible until combat ends.~Fixed move mode being blocked by an error when configuring custom pet buffs.|新增战斗中常驻提示选项。开启后，入战提示会保留到脱战，再播放离战提示。~修复配置宠物自定义增益时，点击解锁移动模式报错并遮挡操作的问题。|新增戰鬥中常駐提示選項，修正設定寵物自訂增益時的移動模式。|Kampfhinweis kann sichtbar bleiben~Verschiebemodus bei eigenen Begleiterbuffs korrigiert.|L’alerte peut rester visible en combat~correction du mode déplacement avec les buffs personnalisés du familier.|La alerta puede permanecer visible en combate~corregido el modo de movimiento con beneficios personalizados de mascota.|L’avviso può restare visibile in combattimento~corretto lo spostamento con i benefici personalizzati del famiglio.|O alerta pode ficar visível em combate~corrigido o modo de mover com bônus personalizados do mascote.|Оповещение может оставаться в бою~исправлено перемещение при настройке эффектов питомца.|전투 알림 유지 옵션을 추가하고 소환수 강화 효과 설정 중 이동 모드를 수정했습니다."},
{858,"2026/11/16","Press the marking shortcut in combat to open the target-marker wheel at the cursor and set or clear a mark with one click.~The mouse controls module and cursor highlight have separate toggles, so shortcuts can stay enabled with the highlight hidden.~On Forever, Class Skill Tracking can import learned Blizzard Essential Cooldowns and follow Blizzard's layout. Sync preserves manual entries and keybinds.~Drag icons directly in the previews of six tracking pages to reorder them. Timers use whole numbers and show durations above one minute in whole minutes. Fixed overlapping timers and interrupted raid vulnerability updates.~Manually entered spell IDs follow the currently learned rank for cooldowns and match active auras by their localized name.~Hover over the top-left corner for online friends and guild members. The scrollable panel uses class colors and offers whisper and invite actions.~Added bag free slots and equipment durability buttons. Hover over the anvil for a slot-by-slot breakdown. The gold-framed dice icon sits to its left.~Targeting the group leader replaces the portrait ornament with the original leader icon. The party indicator sits slightly lower.~With hover-to-show enabled, the experience bar appears when you hover over its position and fades out 10 seconds after you move away.~Added an option to maximize ground vegetation density, off by default.|战斗中按标记快捷键可在鼠标位置打开目标标记轮盘，点击即可为当前目标设置或清除标记。~鼠标功能和光圈独立开关，隐藏光圈后仍可使用已启用的快捷功能。~无限服职业技能监控可导入已学的暴雪主要技能，并跟随官方布局同步。保留手动条目和已有快捷键。~六个监控页面都可直接拖动预览图标排序。倒计时统一用整数，超过一分钟显示整分钟和 m。修复倒计时重叠和团队易伤刷新中断。~手动输入法术 ID 后，技能冷却跟随当前已学的同名法术等级，光环按客户端名称匹配实际效果。~屏幕左上角可悬停查看在线好友与公会成员，名单支持滚动、职业着色、密语及邀请。~新增装备耐久度和背包空位按钮，悬停铁砧可查看各部位耐久度。金框骰子位于铁砧左侧。~选中队长时，目标头像装饰切换为放大的原版队长图标，小队队长图标略微下移。~开启悬停显示后，鼠标移到经验条位置即可显示，移开 10 秒后淡出。~新增最大化地面植被密度选项，默认关闭。|新增好友與公會面板、耐久度和背包按鈕，改善冷卻匯入、監控倒數、法術等級配對及隊長頭像裝飾。|Freundes- und Gildenliste, Haltbarkeit und Taschen~verbesserter Abklingzeitimport, Timer, Zauberränge und Anführerporträts.|Liste d’amis et de guilde, durabilité et sacs~import des recharges, minuteries, rangs de sorts et portraits des chefs améliorés.|Panel de amigos y hermandad, durabilidad y bolsas~mejoras en importación, temporizadores, rangos y retratos de líder.|Pannello amici e gilda, integrità e borse~migliorati importazione, timer, gradi delle magie e ritratti dei capigruppo.|Painel de amigos e guilda, durabilidade e bolsas~melhorias na importação, nos cronômetros, nos graus de feitiço e nos retratos de líder.|Панель друзей и гильдии, прочность и сумки~улучшены импорт, таймеры, ранги заклинаний и портреты лидеров.|친구·길드 패널, 내구도와 가방 버튼을 추가하고 재사용 대기시간 가져오기, 타이머, 주문 등급 및 파티장 초상화를 개선했습니다."},
{810,"2026/11/13","Added an in-combat keybind that opens the target-marker wheel at the cursor. Out of combat, double-click a world unit to open the wheel.~Added always-visible system menu icons and adjustable icon spacing, reflected in the preview.~Improved party portrait refresh when members connect or change state, and fixed odd-numbered rogue combo-point model transitions on Forever.|新增战斗标记快捷键，在鼠标位置直接打开轮盘。脱战时双击场景单位也可打开轮盘。~系统菜单新增图标常驻与间距设置，预览同步反映布局。~改善小队头像刷新时机，修复无限服潜行者奇数连击点模型的过渡显示。|新增戰鬥目標標記輪盤和系統選單圖示設定，改善小隊頭像更新。|Zielmarkierungsrad im Kampf und Menüoptionen~Gruppenporträts aktualisieren zuverlässiger.|Roue de marquage en combat, options du menu système et meilleure actualisation des portraits de groupe.|Rueda de marcas en combate, opciones del menú del sistema y mejor actualización de retratos de grupo.|Ruota dei contrassegni in combattimento, opzioni del menu di sistema e aggiornamento dei ritratti del gruppo migliorato.|Roda de marcas em combate, opções do menu do sistema e atualização melhorada dos retratos do grupo.|Колесо меток в бою, настройки системного меню и улучшенное обновление портретов группы.|전투 대상 징표 휠과 시스템 메뉴 아이콘 옵션을 추가하고 파티 초상화 갱신을 개선했습니다."},
{792,"2026/11/10","Added an option to disable system CPU profiling.~Optimized aura and skill refreshes by batching frequent combat events, and improved handling of protected aura data.~Adjusted party frame updates in raids to reduce the cost of hidden status indicators.|新增关闭系统 CPU 性能记录的选项。~合并战斗中的密集更新事件，优化技能与光环监控，并改进受保护光环数据的处理。~优化团队战斗中的小队框体刷新，减少隐藏状态提示带来的开销。|新增 CPU 效能分析開關，最佳化戰鬥中的光環及技能監控。|Option für CPU-Profiling~Aura- und Fähigkeitsverfolgung im Kampf optimiert.|Option de profilage CPU~suivi des auras et techniques optimisé en combat.|Opción de perfilado de CPU y seguimiento de auras y facultades optimizado en combate.|Opzione per il profiling CPU e monitoraggio di aure e abilità ottimizzato in combattimento.|Opção de perfilamento de CPU e rastreamento de auras e habilidades otimizado em combate.|Настройка профилирования ЦП~оптимизировано отслеживание аур и способностей в бою.|CPU 프로파일링 옵션을 추가하고 전투 중 오라와 기술 추적을 최적화했습니다."},
{785,"2026/11/08","Added individually configurable mouse shortcuts for unit menus, target markers, invites, and focus.~Added a separate mana bar above the player health bar for druids in cat and bear forms, including support for clients with protected mana data.~Improved target-change refresh and clipped bar sweep effects to the fill area.|加入可分别开关的鼠标快捷功能，包括单位菜单、目标标记、邀请和焦点。~德鲁伊在猎豹与熊形态时可在生命条上方查看独立法力条，并兼容法力数据受保护的客户端。~优化目标切换刷新，让血量与资源条的扫光贴合实际填充范围。|新增獨立滑鼠快捷功能及獵豹、熊形態法力條，改善目標更新。|Separate Mausaktionen und Druiden-Manaleiste in Katzen- und Bärengestalt~Zielaktualisierung verbessert.|Raccourcis souris indépendants, barre de mana du druide en félin et en ours, et meilleure actualisation de la cible.|Atajos de ratón independientes, barra de maná de druida en felino y oso, y mejor actualización del objetivo.|Scorciatoie del mouse indipendenti, barra del mana del druido in forma felina e d’orso e aggiornamento del bersaglio migliorato.|Atalhos independentes do mouse, barra de mana do druida em forma felina e de urso e atualização de alvo melhorada.|Отдельные команды мыши, полоска маны друида в облике кошки и медведя, улучшенное обновление цели.|개별 마우스 단축 동작과 표범·곰 변신 중 드루이드 마나 바를 추가하고 대상 갱신을 개선했습니다."},
{765,"2026/11/07","Added party member tooltips with area information.~Added player stance tracking by name or spell ID. Inactive stances hide without taking up space.~Added horizontal cast bar scaling that preserves the end caps and center ornament, and corrected the start of the cast fill.~Added the Simplified Chinese client archive override option, applied after restarting the game.|小队成员鼠标提示会显示所在区域。~新增玩家姿态监控，可按名称或法术 ID 设置，未激活时隐藏且不占位。~施法条可横向缩放，保留两端和中央装饰，并修正读条起始填充。~简体中文客户端新增重启后生效的反和谐选项。|新增隊員提示、姿態監控及施法條橫向縮放。|Gruppen-Tooltips, Haltungsverfolgung und horizontale Zauberleistenskalierung.|Info-bulles des équipiers, suivi des postures et mise à l’échelle horizontale de la barre d’incantation.|Avisos de miembros del grupo, seguimiento de actitudes y escala horizontal de la barra de lanzamiento.|Descrizioni dei membri, monitoraggio delle posture e scala orizzontale della barra di lancio.|Dicas dos membros do grupo, rastreamento de posturas e escala horizontal da barra de lançamento.|Подсказки участников группы, отслеживание стоек и масштабирование полосы произнесения по ширине.|파티원 툴팁, 태세 추적 및 시전 바 가로 크기 설정을 추가했습니다."},
{757,"2026/11/06","Added player buff and usable proc tracking, plus an invert-display option on supported skill and aura entries.~Party frames can display buffs with cooldown sweeps; countdown numbers are hidden.~Interrupted or canceled casts turn red, shake briefly, and fade out.~Restored combat and boss encounter loading conditions for equipment tracking.|新增玩家增益、可用触发技能监控，部分技能及光环条目支持反转显示效果。~小队框体可显示成员增益，保留冷却扫光并隐藏数字。~施法被打断或取消时，施法条变红、短暂震动后淡出。~恢复装备触发监控的战斗中和首领战中加载条件。|新增玩家增益、可用觸發技能與隊伍增益監控，加入施法中斷動畫，恢復裝備監控的戰鬥篩選。|Spieler- und Gruppenbuffs, auslösbare Fähigkeiten und Abbruchanimation~Kampffilter für Ausrüstung wiederhergestellt.|Suivi des améliorations du joueur et du groupe, procs utilisables et animation d’interruption~filtres de combat rétablis pour l’équipement.|Beneficios del jugador y del grupo, activaciones utilizables y animación de interrupción~restaurados los filtros de combate del equipo.|Benefici del giocatore e del gruppo, effetti utilizzabili e animazione di interruzione~ripristinati i filtri di combattimento dell’equipaggiamento.|Bônus do jogador e grupo, efeitos utilizáveis e animação de interrupção~filtros de combate do equipamento restaurados.|Эффекты игрока и группы, доступные срабатывания и анимация прерывания~восстановлены боевые фильтры экипировки.|플레이어·파티 강화 효과와 사용 가능한 발동 추적, 시전 중단 연출을 추가하고 장비 추적 전투 필터를 복원했습니다."},
{745,"2026/11/06","Improved debuff and missing-buff indicators on Forever. Hidden entries no longer leave gaps.~Added optional sounds for cast stages and unified the blue M medallion across clients.~Fixed tooltip anchoring errors when hovering restricted missing-buff icons.|改进无限服目标减益、缺失增益的监控显示，隐藏条目不再占位。~加入可关闭的施法分段音效，统一各客户端的蓝色 M 徽章。~修复悬停受限的缺失增益图标时出现的提示框锚点报错。|改善減益及缺少增益提示，新增施法分段音效並統一藍色 M 圖示。|Verbesserte Debuff- und Fehlbuffanzeigen, Zauberstufentöne und einheitliches blaues M-Symbol.|Indicateurs de malus et d’améliorations manquantes affinés, sons des étapes d’incantation et icône M bleue unifiée.|Indicadores de perjuicios y beneficios ausentes mejorados, sonidos por etapa de lanzamiento e icono M azul unificado.|Indicatori di penalità e benefici mancanti migliorati, suoni delle fasi di lancio e icona M blu unificata.|Indicadores de penalidades e bônus ausentes melhorados, sons das etapas de lançamento e ícone M azul unificado.|Улучшены индикаторы отрицательных и отсутствующих эффектов~звуки стадий произнесения и единый синий значок M.|약화 효과 및 강화 효과 누락 표시를 개선하고 시전 단계 소리와 파란색 M 아이콘을 적용했습니다."},
{731,"2026/11/05","Fixed protected aura button errors in Forever equipment and proc tracking.|修复无限服装备触发监控访问受保护光环按钮时报错。|修正無限服裝備觸發監控存取受保護光環按鈕時的錯誤。|Fehler mit geschützten Auraschaltflächen bei der Ausrüstungsverfolgung auf Forever korrigiert.|Correction des erreurs de boutons d’aura protégés dans le suivi d’équipement sur Forever.|Corregidos errores de botones de aura protegidos en el seguimiento de equipo en Forever.|Corretti gli errori relativi ai pulsanti aura protetti nel monitoraggio dell’equipaggiamento su Forever.|Corrigidos erros de botões de aura protegidos no rastreamento de equipamento em Forever.|Исправлены ошибки защищённых кнопок аур при отслеживании экипировки на Forever.|Forever 장비 효과 추적에서 보호된 오라 버튼 관련 오류를 수정했습니다."},
{729,"2026/11/04","Added stage effects to normal casts, channels, and melee and ranged swing bars.~Editor undo history is retained per module when switching categories or selecting other elements.~Retail rogue combo points support seven points, with green accents on the sixth and seventh points.~Character monitor settings check character and class ownership before using copied data.|普通施法、引导、近战及远程攻击条新增分段特效。~编辑器按模块保留撤销记录，切换子分类或选中其他元素后仍可撤销。~正式服潜行者支持七个连击点，第六和第七点使用绿色。~角色监控配置增加角色和职业归属校验，防止复制存档后覆盖其他角色的监控。|新增施法與攻擊條分段特效、獨立模組復原、盜賊七連擊點支援及監控設定角色歸屬檢查。|Stufeneffekte für Zauber und Angriffe, Rückgängig je Modul, sieben Combopunkte und Charakterprüfung für Einstellungen.|Effets par étape pour incantations et attaques, annulation par module, sept points de combo et vérification du personnage des réglages.|Efectos por etapa de lanzamiento y ataque, deshacer por módulo, siete puntos de combo y verificación de ajustes por personaje.|Effetti per fasi di lancio e attacco, annullamento per modulo, sette punti combo e verifica del personaggio per le impostazioni.|Efeitos por etapa de lançamento e ataque, desfazer por módulo, sete pontos de combo e verificação do personagem nas configurações.|Эффекты стадий произнесения и атак, отмена по модулям, семь приёмов в серии и проверка владельца настроек.|시전·공격 바 단계 효과, 모듈별 실행 취소, 도적 연계 점수 7개 지원과 캐릭터별 설정 검사를 추가했습니다."},
{720,"2026/10/26","Redesigned Retail class resources with specialization-specific artwork and effects.~Added Vengeance Soul Fragments with real aura stack counts and an optional hide-without-target setting for class power points.~Improved empowered cast segments and added configurable abbreviated number formatting.|重制正式服职业资源，按职业和专精应用对应图案与特效。~加入复仇恶魔猎手灵魂残片，按实际光环层数显示。职业资源点新增无目标时隐藏的选项。~改进蓄力施法分段表现，并加入可配置的数值简写。|重製正式服職業資源，新增復仇靈魂裂片，改善蓄力施法及數值簡寫。|Retail-Klassenressourcen überarbeitet, Rachsucht-Seelenfragmente ergänzt, aufgeladene Zauber und Zahlenformat verbessert.|Ressources de classe Retail revues, fragments d’âme de Vengeance ajoutés, sorts renforcés et affichage des nombres améliorés.|Renovados los recursos de clase de Retail, añadidos los fragmentos de alma de Venganza y mejorados los lanzamientos potenciados y el formato numérico.|Risorse di classe Retail rinnovate, frammenti d’anima di Vendetta aggiunti, magie potenziate e numeri migliorati.|Recursos de classe do Retail reformulados, fragmentos de alma de Vingança adicionados, conjurações potencializadas e números melhorados.|Переработаны ресурсы классов Retail, добавлены фрагменты души «Мести», улучшены усиленные заклинания и формат чисел.|본 서버 직업 자원을 개편하고 복수 영혼 파편을 추가했으며, 강화 시전과 숫자 표기를 개선했습니다."},
{700,"2026/10/25","Earliest package in the local archive.|本地归档中最早的版本。|本機封存中最早的版本。|Ältestes Paket im lokalen Archiv.|Plus ancien paquet de l’archive locale.|Paquete más antiguo del archivo local.|Pacchetto più vecchio nell’archivio locale.|Pacote mais antigo no arquivo local.|Самый ранний пакет в локальном архиве.|로컬 보관함에서 가장 오래된 패키지입니다."},
}
local modules={
    Frames={
{1281,"2026/12/30",table.concat({
    "Fixed target of target debuff stacks. Counts now match target debuffs and appear above the cooldown overlay.",
    "修复目标的目标 Debuff 层数显示，数字样式与目标 Debuff 一致，显示在冷却遮罩上方。",
    "修正目標的目標 Debuff 層數顯示，數字樣式與目標 Debuff 一致，顯示在冷卻遮罩上方。",
    "Die Stapel der Schwächungen des Zielziels erscheinen wie beim Ziel über der Abklinganzeige.",
    "Les cumuls des affaiblissements de la cible de la cible s’affichent au-dessus du temps de recharge, comme pour la cible.",
    "Las acumulaciones del objetivo de tu objetivo se muestran sobre la recarga igual que las de tu objetivo.",
    "Le cariche dei debuff del bersaglio del bersaglio appaiono sopra la ricarica come per il bersaglio.",
    "As pilhas dos efeitos negativos do alvo do alvo aparecem sobre a recarga como no alvo.",
    "Количество эффектов на цели цели отображается поверх индикатора восстановления в стиле цели.",
    "대상의 대상 약화 효과 중첩이 대상과 같은 모양으로 재사용 대기시간 표시 위에 나타납니다."
 },"|")},
{1280,"2026/12/25",table.concat({
    "Removed target low-health audio alerts while keeping the threshold and customizable color.",
    "移除目标低血量声音，保留生命值阈值和自定义颜色。",
    "Entfernt den Zielton bei wenig Gesundheit. Schwelle und Farbe bleiben einstellbar.",
    "Suppression du son de vie basse de la cible. Le seuil et la couleur restent réglables.",
    "Se elimina el aviso sonoro de salud baja del objetivo. Se conservan el umbral y el color.",
    "Rimosso il suono di salute bassa del bersaglio. Soglia e colore restano configurabili.",
    "Removido o alerta sonoro de vida baixa do alvo. O limite e a cor continuam configuráveis.",
    "Звуковое предупреждение о низком здоровье цели удалено. Порог и цвет можно настроить.",
    "대상의 낮은 생명력 소리 알림을 제거했습니다. 기준값과 색상은 계속 설정할 수 있습니다.",
    "移除目標低生命值音效，保留生命值門檻及自訂顏色。"
 },"|")},
{1279,"2026/12/25",table.concat({
    "Try the client health calculator for low target health alerts when direct readings are unavailable.",
    "目标血量不可读时，尝试通过客户端生命值计算器判断低血量语音。",
    "目標血量無法讀取時，嘗試透過用戶端生命值計算器判斷低血量語音。",
    "Bei fehlenden Lebenswerten den Lebensrechner für Zielwarnungen versuchen.",
    "Si la vie de la cible est indisponible, essayer le calculateur du client pour les alertes.",
    "Si no se puede leer la salud del objetivo, intentar usar el cálculo del cliente para los avisos.",
    "Se la salute del bersaglio non è disponibile, provare il calcolatore del client per gli avvisi.",
    "Se a vida do alvo não estiver disponível, tentar usar o cálculo do cliente para alertas.",
    "Если здоровье цели недоступно, для предупреждений используется расчёт клиента при наличии данных.",
    "대상 생명력을 읽을 수 없을 때 클라이언트의 생명력 계산기로 경고 조건을 확인합니다."
 },"|")},
{1278,"2026/12/25",table.concat({
    "Target alerts also use readable health threshold results. Recent alert diagnostics survive UI reloads in character saves.",
    "目标低血量语音可使用客户端提供的可读阈值结果，角色存档保留重载前的提示记录。",
    "目標低生命值語音可使用用戶端提供的可讀門檻結果，角色存檔保留重新載入前的提示記錄。",
    "Zielwarnungen nutzen auch lesbare Schwellenwerte. Die letzten Diagnosedaten bleiben beim Neuladen im Charakterprofil erhalten.",
    "Les alertes utilisent aussi le résultat lisible du seuil de vie. Le diagnostic est conservé par personnage après rechargement.",
    "Los avisos usan también el resultado legible del umbral de salud. El diagnóstico se conserva por personaje al recargar.",
    "Gli avvisi usano anche il risultato leggibile della soglia di salute. La diagnostica resta salvata per personaggio dopo la ricarica.",
    "Os alertas também usam o resultado legível do limite de vida. O diagnóstico fica salvo por personagem após recarregar.",
    "Оповещения учитывают доступный результат проверки порога здоровья. Данные диагностики сохраняются для персонажа при перезагрузке.",
    "대상의 생명력 기준 판정 결과를 읽을 수 있으면 알림에 활용합니다. UI를 다시 불러와도 캐릭터별 진단 기록이 유지됩니다."
 },"|")},
{1277,"2026/12/25",table.concat({
    "Target health alerts can use available missing health data. Recent detection and playback results are saved locally.",
    "目标低血量提示可使用已损失生命值判断阈值，并在本地记录最近的检测和播放结果。",
    "目標低血量提示可使用已損失生命值判斷門檻，並在本機記錄最近的偵測和播放結果。",
    "Zielwarnungen können fehlende Gesundheit nutzen. Die letzten Prüfungen und Wiedergabeergebnisse werden lokal gespeichert.",
    "Les alertes de cible peuvent utiliser les points de vie manquants. Les derniers résultats de détection et de lecture sont conservés localement.",
    "Las alertas pueden usar la salud que le falta al objetivo. Los últimos resultados de detección y reproducción se guardan localmente.",
    "Gli avvisi possono usare la salute mancante del bersaglio. Gli ultimi risultati di rilevamento e riproduzione vengono salvati localmente.",
    "Os alertas podem usar a vida perdida do alvo. Os resultados recentes de detecção e reprodução são salvos localmente.",
    "Для оповещения можно использовать недостающее здоровье цели. Последние результаты проверки и воспроизведения сохраняются локально.",
    "대상의 잃은 생명력으로도 알림 기준을 확인하며 최근 감지 및 재생 결과를 로컬에 저장합니다."
 },"|")},
{1276,"2026/12/25",table.concat({
    "Target health alerts now play once per selection when current health is below the threshold, including when you select a target already below it.",
    "目标当前生命值低于阈值时播报，每次选中目标只播一次。选中时已低于阈值也会播报。",
    "目標目前生命值低於門檻時播報，每次選取目標只播一次。選取時已低於門檻也會播報。",
    "Der Hinweis ertönt pro Zielauswahl einmal, sobald die Gesundheit unter dem Schwellenwert liegt, auch wenn sie bereits bei der Auswahl darunter liegt.",
    "Une seule annonce est jouée par sélection lorsque la vie de la cible est sous le seuil, même si elle est déjà basse à la sélection.",
    "El aviso se reproduce una vez por selección si la salud del objetivo está por debajo del umbral, incluso al seleccionarlo.",
    "L’avviso viene riprodotto una volta per selezione se la salute del bersaglio è sotto la soglia, anche al momento della selezione.",
    "O alerta toca uma vez por seleção quando a vida do alvo está abaixo do limite, inclusive se já estiver baixa ao selecioná-lo.",
    "Сигнал звучит один раз за выбор цели, если её здоровье ниже порога, в том числе в момент выбора.",
    "대상의 생명력이 기준보다 낮으면 대상 선택당 한 번만 알립니다. 선택할 때 이미 기준보다 낮아도 알립니다."
 },"|")},
{1275,"2026/12/25",table.concat({
    "Improved target low-health voice alerts in both layouts when a readable health percentage is available.",
    "改进标准和极简模式的目标低血量语音检测，在可读取血量百分比时按阈值播报。",
    "改善標準和極簡模式的目標低血量語音偵測，在可讀取血量百分比時依門檻播報。",
    "Die Sprachwarnung bei niedriger Zielgesundheit nutzt in beiden Layouts den verfügbaren Gesundheitsprozentsatz.",
    "Dans les deux dispositions, l’alerte vocale de vie faible utilise désormais le pourcentage de vie disponible de la cible.",
    "Se ha mejorado el aviso de voz de salud baja del objetivo en ambos diseños cuando se puede leer el porcentaje de salud.",
    "Migliorato l’avviso vocale di salute bassa del bersaglio in entrambi i layout quando la percentuale di salute è accessibile.",
    "Melhorado o aviso de voz de vida baixa do alvo nos dois layouts quando a porcentagem de vida está disponível.",
    "Улучшено голосовое оповещение о низком здоровье цели в обоих режимах, когда доступен процент здоровья.",
    "두 레이아웃에서 대상의 생명력 비율을 읽을 수 있을 때 낮은 생명력 음성 알림이 작동하도록 개선했습니다."
 },"|")},
{1274,"2026/12/25",table.concat({
    "Added an English gnome voice for the target low-health alert in both layouts. Chinese interfaces use the Chinese recording.",
    "两种模式的目标低血量提示新增侏儒女声英文版，中文界面播放中文。",
    "兩種模式的目標低血量提示新增地精女聲英文版，中文介面播放中文。",
    "Beide Layouts bieten jetzt eine englische Gnomenstimme bei niedriger Zielgesundheit. Die chinesische Oberfläche verwendet die chinesische Aufnahme.",
    "Les deux dispositions proposent une voix de gnome en anglais pour la vie faible de la cible. L’interface chinoise utilise la version chinoise.",
    "Ambos diseños incluyen una voz de gnoma en inglés para la salud baja del objetivo. La interfaz en chino usa la grabación china.",
    "Entrambi i layout includono una voce di gnoma in inglese per la salute bassa del bersaglio. L’interfaccia cinese usa la registrazione cinese.",
    "Os dois layouts incluem voz de gnoma em inglês para a vida baixa do alvo. A interface em chinês usa a gravação chinesa.",
    "В обоих режимах добавлена английская озвучка низкого здоровья цели голосом гномки. В китайском интерфейсе звучит китайская запись.",
    "두 레이아웃의 대상 저생명력 알림에 영어 노움 여성 음성을 추가했습니다. 중국어 인터페이스에서는 중국어 음성이 재생됩니다."
 },"|")},
{1273,"2026/12/25",table.concat({
    "Minimal mode now supports target low-health colors. Both layouts have an optional execute callout, enabled by default.~Boss frames now show debuffs and the spell name below the cast bar.",
    "极简模式新增目标低血量变色。两种模式均支持斩杀语音，默认开启。~首领框体新增减益图标，施法条下方显示施法名称。",
    "極簡模式新增目標低血量變色。兩種模式均支援斬殺語音，預設開啟。~首領框體新增減益圖示，施法條下方顯示施法名稱。",
    "Der Minimalmodus unterstützt die Farbe für niedrige Zielgesundheit. Beide Layouts haben einen standardmäßig aktiven Sprachhinweis.~Bossrahmen zeigen Schwächungen und den Zaubernamen unter der Zauberleiste.",
    "Le mode minimal permet de colorer la vie faible de la cible. Les deux modes proposent une annonce vocale activée par défaut.~Les cadres de boss affichent les affaiblissements et le nom du sort sous la barre d’incantation.",
    "El modo mínimo cambia el color con poca salud. Ambos diseños incluyen un aviso de voz activado por defecto.~Los marcos de jefe muestran perjuicios y el nombre del hechizo bajo la barra de lanzamiento.",
    "La modalità minima supporta il colore di salute bassa. Entrambi i layout offrono un avviso vocale attivo per impostazione predefinita.~I riquadri dei boss mostrano i malus e il nome dell’incantesimo sotto la barra di lancio.",
    "O modo mínimo oferece uma cor para vida baixa do alvo. Os dois layouts têm aviso de voz ativo por padrão.~Os quadros de chefe mostram efeitos negativos e o nome do feitiço sob a barra de lançamento.",
    "В минимальном режиме добавлен цвет низкого здоровья цели. В обоих режимах по умолчанию включена голосовая подсказка.~Рамки боссов показывают ослабления и название заклинания под полосой применения.",
    "최소 모드에 대상의 낮은 생명력 색상을 추가했습니다. 두 모드 모두 마무리 음성이 기본으로 켜집니다.~우두머리 프레임에 약화 효과와 시전 바 아래 주문 이름을 표시합니다."
 },"|")},
{1272,"2026/12/25",table.concat({
    "Target of target now shows debuffs with adjustable scale, count, rows and offsets.~Fixed truncated target health in Minimal mode and missing or thin boss health bars when health data is restricted.",
    "目标的目标新增减益图标，可调缩放、数量、每行数量和偏移。~修复极简模式目标生命值截断，以及血量受限时首领血条消失或过细的问题。",
    "目標的目標新增減益圖示，可調縮放、數量、每列數量和偏移。~修正極簡模式目標生命值截斷，以及血量受限時首領血條消失或過細的問題。",
    "Das Ziel des Ziels zeigt Schwächungen mit einstellbarer Größe, Anzahl, Zeilen und Position.~Abgeschnittene Zielgesundheit im Minimalmodus und fehlende oder schmale Bossleisten bei eingeschränkten Daten wurden korrigiert.",
    "La cible de la cible affiche les affaiblissements avec taille, nombre, lignes et décalages réglables.~Correction des points de vie tronqués en mode minimal et des barres de boss absentes ou trop fines lorsque les données sont limitées.",
    "El objetivo del objetivo muestra perjuicios con tamaño, cantidad, filas y posición ajustables.~Se corrigieron la salud recortada en modo mínimo y las barras de jefe ausentes o muy finas con datos restringidos.",
    "Il bersaglio del bersaglio mostra i malus con scala, quantità, righe e posizione regolabili.~Corretti i valori troncati in modalità minima e le barre dei boss assenti o sottili con dati limitati.",
    "O alvo do alvo mostra efeitos negativos com escala, quantidade, linhas e posição ajustáveis.~Corrigida a vida truncada no modo mínimo e as barras de chefe ausentes ou finas com dados restritos.",
    "Для цели цели добавлены ослабления с настройкой масштаба, количества, рядов и смещения.~Исправлены обрезанные значения здоровья в минимальном режиме и исчезающие или тонкие полосы боссов.",
    "대상의 대상에 약화 효과를 표시하고 크기, 개수, 행 및 위치를 조절할 수 있습니다.~최소 모드에서 대상 생명력이 잘리거나 제한된 정보로 우두머리 생명력 바가 사라지고 얇아지던 문제를 수정했습니다."
 },"|")},
{1271,"2026/12/25",table.concat({
    "Updated the add-on list description and setup instructions.",
    "更新插件列表中的功能说明和设置入口。",
    "更新插件列表中的功能說明和設定入口。",
    "Beschreibung und Einrichtungshinweise in der Add-on-Liste aktualisiert.",
    "Description et instructions de configuration mises à jour dans la liste des extensions.",
    "Se actualizaron la descripción y las instrucciones de configuración en la lista de accesorios.",
    "Descrizione e istruzioni di configurazione aggiornate nell’elenco degli addon.",
    "Descrição e instruções de configuração atualizadas na lista de addons.",
    "Обновлены описание и инструкции по настройке в списке модификаций.",
    "애드온 목록의 기능 설명과 설정 안내를 업데이트했습니다."
 },"|")},
{1270,"2026/12/24",table.concat({
    "Target health in Minimal mode now expands to fit the full number.",
    "极简模式下，目标生命值随数字长度调整显示宽度，避免截断。",
    "極簡模式下，目標生命值會依數字長度調整顯示寬度，避免截斷。",
    "Im Minimalmodus passt sich die Breite der Zielgesundheit an die vollständige Zahl an.",
    "En mode minimal, la largeur des points de vie de la cible s’adapte au nombre complet.",
    "En el modo minimalista, el valor de salud del objetivo se amplía para mostrar todas las cifras.",
    "In modalità minimale, il valore della salute del bersaglio si allarga per mostrare tutte le cifre.",
    "No modo minimalista, a vida do alvo se ajusta para exibir todos os dígitos.",
    "В минимальном режиме ширина поля здоровья цели подстраивается под число.",
    "미니멀 모드에서 대상의 생명력 숫자가 잘리지 않도록 표시 너비를 자동으로 조절합니다."
 },"|")},
{1260,"2026/12/24",table.concat({
    "Target-of-target debuffs support horizontal and vertical offsets.",
    "目标的目标减益图标支持 X 和 Y 偏移。",
    "目標的目標減益圖示支援 X 和 Y 偏移。",
    "Die Schwächungen des Zielziels lassen sich horizontal und vertikal verschieben.",
    "Les affaiblissements de la cible de la cible peuvent être décalés horizontalement et verticalement.",
    "Los perjuicios del objetivo del objetivo admiten desplazamiento horizontal y vertical.",
    "Le penalità del bersaglio del bersaglio si possono spostare in orizzontale e in verticale.",
    "Os efeitos negativos do alvo do alvo podem ser deslocados na horizontal e na vertical.",
    "Значки ослаблений цели цели можно сдвигать по горизонтали и вертикали.",
    "대상의 대상 약화 효과 아이콘 위치를 가로와 세로로 조절할 수 있습니다."
 },"|")}
    },
    Monitors={
{1247,"2026/12/25",table.concat({
    "Forever skill trackers 1 and 2 show effect duration before cooldown and glow only while the effect is active.~Fixed a startup error in raid vulnerability tracking when a saved spell name still needs to be resolved.",
    "无限服职业技能监控 1 和 2 优先显示效果持续时间，结束后显示冷却，发光仅在效果生效时出现。~修复团队易伤监控在启动时解析已保存法术名称可能报错的问题。",
    "無限服職業技能監控 1 和 2 優先顯示效果持續時間，結束後顯示冷卻，僅在效果生效時發光。~修正團隊易傷監控在啟動時解析已儲存法術名稱可能出錯的問題。",
    "Die Fertigkeitsanzeigen 1 und 2 auf Forever zeigen erst die Effektdauer, dann die Abklingzeit und leuchten nur während des Effekts.~Ein Startfehler bei der Auflösung gespeicherter Zaubernamen in der Schlachtzugs-Verwundbarkeitsanzeige wurde behoben.",
    "Sur Forever, les suivis 1 et 2 affichent la durée de l’effet avant la recharge et brillent seulement pendant l’effet.~Correction d’une erreur au démarrage lors de la résolution des noms de sorts enregistrés dans le suivi des vulnérabilités de raid.",
    "En Forever, los seguimientos 1 y 2 muestran primero la duración y luego la reutilización. Solo brillan durante el efecto.~Se corrigió un error al iniciar el seguimiento de vulnerabilidades de banda con nombres de hechizos guardados.",
    "Su Forever, i monitor 1 e 2 mostrano prima la durata e poi il recupero. Si illuminano solo durante l’effetto.~Corretto un errore all’avvio durante la risoluzione dei nomi degli incantesimi salvati nel monitoraggio delle vulnerabilità del gruppo d’incursione.",
    "No Forever, os monitores 1 e 2 mostram a duração antes da recarga e brilham apenas durante o efeito.~Corrigido um erro ao iniciar o monitoramento de vulnerabilidades de raide com nomes de feitiços salvos.",
    "На Forever индикаторы 1 и 2 показывают сначала длительность эффекта, потом восстановление. Свечение активно только во время эффекта.~Исправлена ошибка при запуске отслеживания уязвимостей рейда с сохранёнными названиями заклинаний.",
    "Forever 기술 추적 1과 2는 효과 지속 시간을 먼저 표시하고 종료 후 재사용 대기시간을 표시합니다. 효과가 유지될 때만 빛납니다.~공격대 취약점 추적이 시작될 때 저장된 주문 이름을 확인하는 과정에서 발생하던 오류를 수정했습니다."
 },"|")},
{1246,"2026/12/25",table.concat({
    "Updated the add-on list description and setup instructions.",
    "更新插件列表中的功能说明和设置入口。",
    "更新插件列表中的功能說明和設定入口。",
    "Beschreibung und Einrichtungshinweise in der Add-on-Liste aktualisiert.",
    "Description et instructions de configuration mises à jour dans la liste des extensions.",
    "Se actualizaron la descripción y las instrucciones de configuración en la lista de accesorios.",
    "Descrizione e istruzioni di configurazione aggiornate nell’elenco degli addon.",
    "Descrição e instruções de configuração atualizadas na lista de addons.",
    "Обновлены описание и инструкции по настройке в списке модификаций.",
    "애드온 목록의 기능 설명과 설정 안내를 업데이트했습니다."
 },"|")},
{1245,"2026/12/24",table.concat({
    "Fixed a startup error in raid vulnerability tracking when a saved spell name still needs to be resolved.",
    "修复团队易伤监控在启动时解析已保存法术名称可能报错的问题。",
    "修正團隊易傷監控在啟動時解析已儲存法術名稱可能出錯的問題。",
    "Ein Startfehler bei der Auflösung gespeicherter Zaubernamen in der Schlachtzugs-Verwundbarkeitsanzeige wurde behoben.",
    "Correction d’une erreur au démarrage lors de la résolution des noms de sorts enregistrés dans le suivi des vulnérabilités de raid.",
    "Se corrigió un error al iniciar el seguimiento de vulnerabilidades de banda con nombres de hechizos guardados.",
    "Corretto un errore all’avvio durante la risoluzione dei nomi degli incantesimi salvati nel monitoraggio delle vulnerabilità del gruppo d’incursione.",
    "Corrigido um erro ao iniciar o monitoramento de vulnerabilidades de raide com nomes de feitiços salvos.",
    "Исправлена ошибка при запуске отслеживания уязвимостей рейда с сохранёнными названиями заклинаний.",
    "공격대 취약점 추적이 시작될 때 저장된 주문 이름을 확인하는 과정에서 발생하던 오류를 수정했습니다."
 },"|")},
{1244,"2026/12/23",table.concat({
    "The custom code editor uses the new input style and highlights the focused field.",
    "自定义代码编辑器采用新版输入框，聚焦时高亮。",
    "自訂程式碼編輯器採用新版輸入框，取得焦點時醒目顯示。",
    "Der Editor für eigenen Code hebt das aktive Eingabefeld hervor.",
    "L’éditeur de code personnalisé met en évidence le champ actif.",
    "El editor de código personalizado resalta el campo activo.",
    "L’editor del codice personalizzato evidenzia il campo attivo.",
    "O editor de código personalizado destaca o campo em foco.",
    "Редактор пользовательского кода подсвечивает активное поле ввода.",
    "사용자 코드 편집기에서 입력 중인 칸을 강조합니다."
 },"|")}
    },
    Utilities={
{1219,"2026/12/28",table.concat({
    "Moved Voice Enhancement from Utilities to Voice and renamed the overview row to Voice module. Existing voice settings are retained.",
    "人声增强由辅助移至语音。总览改为「语音模块」，保留原有人声设置。",
    "人聲增強由輔助移至語音。總覽改為「語音模組」，保留原有人聲設定。",
    "Die Kampfsprachen wurden von den Hilfsfunktionen zu Stimmen verschoben. Einstellungen bleiben erhalten.",
    "Les voix de combat passent des utilitaires au module vocal. Les réglages sont conservés.",
    "Las voces de combate pasan de Utilidades a Voz. Los ajustes se conservan.",
    "Le voci di combattimento passano da Utilità a Voce. Le impostazioni vengono conservate.",
    "As vozes de combate passam de Utilitários para Voz. As configurações são preservadas.",
    "Боевые голоса перенесены из утилит в модуль озвучки. Настройки сохранены.",
    "전투 음성 강화가 보조에서 음성으로 이동합니다. 기존 설정은 유지됩니다."
 },"|")},
{1218,"2026/12/25",table.concat({
    "Utilities now have a separate add-on for chat buttons, system menus, experience, mouse tools, combat notices and enhanced voices.",
    "辅助模块独立安装，包含聊天按钮、系统菜单、经验条、鼠标功能、战斗提示和人声增强。",
    "輔助模組可獨立安裝，包含聊天按鈕、系統選單、經驗條、滑鼠功能、戰鬥提示和人聲增強。",
    "Das eigene Hilfsmodul enthält Chatknöpfe, Systemmenü, Erfahrungsleiste, Mausfunktionen, Kampfhinweise und Stimmen.",
    "Le module utilitaire regroupe les boutons de discussion, le menu système, l’expérience, la souris, les alertes de combat et les voix.",
    "El módulo de utilidades incluye botones de chat, menú del sistema, experiencia, ratón, avisos de combate y voces.",
    "Il modulo utilità include pulsanti chat, menu di sistema, esperienza, mouse, avvisi di combattimento e voci.",
    "O módulo de utilitários reúne botões de chat, menu do sistema, experiência, mouse, alertas de combate e vozes.",
    "Отдельный модуль включает кнопки чата, системное меню, опыт, функции мыши, боевые уведомления и озвучку.",
    "보조 모듈에 채팅 버튼, 시스템 메뉴, 경험치 바, 마우스 기능, 전투 알림, 음성 효과가 포함됩니다."
 },"|")},
{1217,"2026/12/25",table.concat({
    "Updated the add-on list description and setup instructions.",
    "更新插件列表中的功能说明和设置入口。",
    "更新插件列表中的功能說明和設定入口。",
    "Beschreibung und Einrichtungshinweise in der Add-on-Liste aktualisiert.",
    "Description et instructions de configuration mises à jour dans la liste des extensions.",
    "Se actualizaron la descripción y las instrucciones de configuración en la lista de accesorios.",
    "Descrizione e istruzioni di configurazione aggiornate nell’elenco degli addon.",
    "Descrição e instruções de configuração atualizadas na lista de addons.",
    "Обновлены описание и инструкции по настройке в списке модификаций.",
    "애드온 목록의 기능 설명과 설정 안내를 업데이트했습니다."
 },"|")},
{1216,"2026/12/22",table.concat({
    "Utilities now have a separate add-on for chat buttons, system menus, experience, mouse tools, combat notices and enhanced voices.",
    "辅助模块独立安装，包含聊天按钮、系统菜单、经验条、鼠标功能、战斗提示和人声增强。",
    "輔助模組可獨立安裝，包含聊天按鈕、系統選單、經驗條、滑鼠功能、戰鬥提示和人聲增強。",
    "Das eigene Hilfsmodul enthält Chatknöpfe, Systemmenü, Erfahrungsleiste, Mausfunktionen, Kampfhinweise und Stimmen.",
    "Le module utilitaire regroupe les boutons de discussion, le menu système, l’expérience, la souris, les alertes de combat et les voix.",
    "El módulo de utilidades incluye botones de chat, menú del sistema, experiencia, ratón, avisos de combate y voces.",
    "Il modulo utilità include pulsanti chat, menu di sistema, esperienza, mouse, avvisi di combattimento e voci.",
    "O módulo de utilitários reúne botões de chat, menu do sistema, experiência, mouse, alertas de combate e vozes.",
    "Отдельный модуль включает кнопки чата, системное меню, опыт, функции мыши, боевые уведомления и озвучку.",
    "보조 모듈에 채팅 버튼, 시스템 메뉴, 경험치 바, 마우스 기능, 전투 알림, 음성 효과가 포함됩니다."
 },"|")}
    },
    Boss={
{1273,"2026/12/25",table.concat({
    "Added male gnome and draenei voices in English and Chinese for boss and class alerts on Forever. Choose a voice independently for each module.",
    "无限服首领预警和职业语音新增侏儒男声与德莱尼男声，支持中英文。两个模块可独立选择音色。",
    "無限服首領預警和職業語音新增地精男聲與德萊尼男聲，支援中英文。兩個模組可獨立選擇音色。",
    "Auf Forever gibt es für Boss- und Klassenwarnungen neue männliche Gnomen- und Draeneistimmen auf Englisch und Chinesisch. Die Stimme lässt sich für jedes Modul separat wählen.",
    "Sur Forever, les alertes de boss et de classe proposent des voix masculines de gnome et de draeneï en anglais et en chinois. Chaque module a son propre choix de voix.",
    "En Forever, los avisos de jefe y clase incluyen voces masculinas de gnomo y draenei en inglés y chino. Elige la voz de cada módulo por separado.",
    "Su Forever, gli avvisi dei boss e di classe offrono voci maschili di gnomo e draenei in inglese e cinese. Ogni modulo ha una scelta indipendente.",
    "No Forever, os alertas de chefe e classe ganharam vozes masculinas de gnomo e draenei em inglês e chinês. Escolha a voz de cada módulo separadamente.",
    "На Forever добавлены мужские голоса гнома и дренея на английском и китайском для оповещений о боссах и классовых умениях. Голос выбирается отдельно для каждого модуля.",
    "Forever의 우두머리 및 직업 알림에 영어와 중국어 노움 남성 및 드레나이 남성 음성을 추가했습니다. 모듈별로 음성을 선택할 수 있습니다."
 },"|")},
{1272,"2026/12/25",table.concat({
    "Forever adds separate raid alerts for the Barrow Deeps, Hyjal Summit and Onyxia. Configure 120 cues across 23 encounters by boss and role.~Move and scale the glass alert banners. They show spell and action icons, a countdown and up to three concurrent alerts.~English and Chinese boss calls use gnome or blood elf voices, put actions first and prioritize urgent cues.~Expanded DBM support and debuff checks. Shriek warns on cast only, Multi-Shot gives a text-only advance warning and Mournful Blow has two alerts.",
    "无限服新增深穴、海加尔峰和奥妮克希亚独立预警，23 场首领战共 120 条提示，可按首领和职责设置。~玻璃提示条可移动和缩放，显示法术、行动图标和倒计时，最多同时显示三条。~首领语音支持中英文侏儒和血精灵女声，先报行动，优先播放紧急提示。~扩展 DBM 识别和减益补查。尖啸仅施放时提醒，多重射击提前预警仅显示文字，悲哀之击分两次提醒。",
    "無限服新增深穴、海加爾峰和奧妮克希亞獨立預警，23 場首領戰共 120 條提示，可依首領和職責設定。~玻璃提示條可移動和縮放，顯示法術、行動圖示和倒數計時，最多同時顯示三條。~首領語音支援中英文侏儒和血精靈女聲，先報行動，優先播放緊急提示。~擴充 DBM 識別和減益補查。尖嘯僅施放時提醒，多重射擊提前預警僅顯示文字，悲哀之擊分兩次提醒。",
    "Forever bietet 120 getrennte Warnungen für 23 Kämpfe in den Grabhöhlen, auf dem Hyjalgipfel und bei Onyxia. Konfiguration nach Boss und Rolle.~Die verschiebbaren und skalierbaren Banner zeigen Zauber, Aktionen und einen Countdown. Bis zu drei Hinweise erscheinen gleichzeitig.~Englische und chinesische Bossansagen mit Gnomen- oder Blutelfenstimme nennen zuerst die Aktion und priorisieren dringende Hinweise.~Mehr DBM-Meldungen und Schwächungsprüfungen. Schrei warnt beim Wirken, Mehrfachschuss vorab nur per Text und Trauerschlag zweimal.",
    "Forever propose 120 alertes pour 23 combats dans les profondeurs du tertre, au sommet d’Hyjal et chez Onyxia. Réglages par boss et rôle.~Les bandeaux déplaçables et redimensionnables affichent les sorts, les actions et un compte à rebours. Trois alertes peuvent apparaître à la fois.~Les annonces en anglais et en chinois utilisent une voix de gnome ou d’elfe de sang. L’action et les alertes urgentes sont prioritaires.~Prise en charge étendue de DBM et des affaiblissements. Cri alerte à l’incantation, Tir multiple prévient par texte et Coup funeste a deux alertes.",
    "Forever incluye 120 avisos para 23 encuentros en las profundidades del túmulo, la cima de Hyjal y Onyxia. Configuración por jefe y función.~Los avisos se pueden mover y escalar. Muestran hechizos, acciones y cuenta atrás, con hasta tres avisos simultáneos.~Las voces de gnoma o elfa de sangre en inglés y chino indican primero la acción y priorizan los avisos urgentes.~Más avisos de DBM y comprobaciones de perjuicios. Chillido avisa al lanzar, Disparo múltiple anticipa solo por texto y Golpe lúgubre tiene dos avisos.",
    "Forever offre 120 avvisi per 23 scontri nelle profondità del tumulo, sulla vetta di Hyjal e da Onyxia. Impostazioni per boss e ruolo.~I banner mobili e scalabili mostrano incantesimi, azioni e conto alla rovescia. Fino a tre avvisi contemporanei.~Le voci di gnoma o elfa del sangue in inglese e cinese indicano prima l’azione e danno precedenza agli avvisi urgenti.~Più avvisi DBM e controlli dei malus. Stridio avvisa al lancio, Tiro multiplo anticipa solo con testo e Colpo funesto ha due avvisi.",
    "Forever oferece 120 alertas para 23 encontros nas profundezas do túmulo, no Monte Hyjal e em Onyxia. Ajustes por chefe e função.~Os avisos móveis e redimensionáveis mostram feitiços, ações e contagem regressiva. Até três alertas simultâneos.~Vozes de gnoma ou elfa sangrenta em inglês e chinês indicam primeiro a ação e priorizam alertas urgentes.~Mais avisos do DBM e verificações de efeitos negativos. Guincho avisa ao lançar, Tiro Múltiplo antecipa só por texto e Golpe Lúgubre tem dois avisos.",
    "На Forever доступны 120 оповещений для 23 боёв в глубинах кургана, на вершине Хиджала и у Ониксии. Настройки по боссу и роли.~Перемещаемые панели с настройкой масштаба показывают заклинания, действия и отсчёт. Одновременно до трёх предупреждений.~Голоса гномки и эльфийки крови на английском и китайском сначала называют действие. Срочные предупреждения имеют приоритет.~Расширена поддержка DBM и проверка ослаблений. Визг отмечается при применении, Залп заранее только текстом, Скорбный удар дважды.",
    "Forever의 고분 심층, 하이잘 정상, 오닉시아 전투 23개에 알림 120개가 추가되었습니다. 우두머리와 역할별 설정이 가능합니다.~알림 배너를 이동하고 크기를 조정할 수 있습니다. 주문, 행동 아이콘과 카운트다운을 최대 세 줄까지 표시합니다.~영어 및 중국어 노움과 블러드 엘프 음성으로 행동을 먼저 안내하며 긴급 알림을 우선합니다.~DBM 및 약화 효과 확인을 개선했습니다. 비명은 시전 시에만, 일제 사격은 사전 문자로만, 비탄의 일격은 두 번 알립니다."
 },"|")},
{1271,"2026/12/25",table.concat({
    "The add-on list and overview now show the same version for each installed module. Compatibility is checked separately.",
    "插件列表和总览显示相同的模块版本号。核心兼容性单独检查。",
    "插件列表和總覽顯示相同的模組版本號。核心相容性單獨檢查。",
    "Die Add-on-Liste und die Übersicht zeigen dieselbe Modulversion. Die Kompatibilität wird separat geprüft.",
    "La liste des extensions et la vue d’ensemble affichent la même version du module. La compatibilité est vérifiée séparément.",
    "La lista de accesorios y la vista general muestran la misma versión del módulo. La compatibilidad se comprueba por separado.",
    "L’elenco degli addon e la panoramica mostrano la stessa versione del modulo. La compatibilità viene verificata separatamente.",
    "A lista de addons e a visão geral mostram a mesma versão do módulo. A compatibilidade é verificada separadamente.",
    "В списке модификаций и обзоре указана одна и та же версия модуля. Совместимость проверяется отдельно.",
    "애드온 목록과 개요에 동일한 모듈 버전이 표시됩니다. 호환성은 별도로 확인합니다."
 },"|")},
{1270,"2026/12/25",table.concat({
    "Updated the add-on list description and setup instructions.",
    "更新插件列表中的功能说明和设置入口。",
    "更新插件列表中的功能說明和設定入口。",
    "Beschreibung und Einrichtungshinweise in der Add-on-Liste aktualisiert.",
    "Description et instructions de configuration mises à jour dans la liste des extensions.",
    "Se actualizaron la descripción y las instrucciones de configuración en la lista de accesorios.",
    "Descrizione e istruzioni di configurazione aggiornate nell’elenco degli addon.",
    "Descrição e instruções de configuração atualizadas na lista de addons.",
    "Обновлены описание и инструкции по настройке в списке модификаций.",
    "애드온 목록의 기능 설명과 설정 안내를 업데이트했습니다."
 },"|")},
{1269,"2026/12/24",table.concat({
    "All 119 spoken boss alerts were rewritten and recorded as short combat instructions in both voices and languages.",
    "重写并重录 119 条首领语音，让行动指令和技能名自然连贯。侏儒与血精灵女声均提供中英文。",
    "重寫並重錄 119 條首領語音，讓行動指令和技能名稱自然連貫。地精與血精靈女聲均提供中英文。",
    "119 Bossansagen wurden als kurze Kampfanweisungen in beiden Stimmen und Sprachen neu aufgenommen.",
    "Les 119 alertes vocales de boss ont été réécrites et réenregistrées avec les deux voix dans les deux langues.",
    "Se reescribieron y grabaron de nuevo los 119 avisos de jefe con ambas voces en los dos idiomas.",
    "I 119 avvisi vocali dei boss sono stati riscritti e registrati di nuovo con entrambe le voci nelle due lingue.",
    "Os 119 alertas de chefe foram reescritos e regravados com as duas vozes nos dois idiomas.",
    "119 голосовых предупреждений о боссах переписаны и записаны заново на двух языках двумя голосами.",
    "우두머리 음성 알림 119개를 짧은 전투 지시로 다시 써서 두 음성과 두 언어로 녹음했습니다."
 },"|")},
{1268,"2026/12/24",table.concat({
    "Improved detection of Multi-Shot and Freezing Arrow on Tracker Stillwind.~The early Multi-Shot warning is text only.",
    "改进追踪者静风的多重射击和冰冻之箭识别。~多重射击提前预警只显示文字。",
    "改善追蹤者靜風的多重射擊和冰凍之箭辨識。~多重射擊提前預警只顯示文字。",
    "Die Erkennung von Mehrfachschuss und Gefrierpfeil wurde verbessert.~Die Vorwarnung für Mehrfachschuss erscheint nur als Text.",
    "La détection du Tir multiple et de la Flèche givrante a été améliorée.~La préalerte du Tir multiple est uniquement textuelle.",
    "Se mejoró la detección de Multidisparo y Flecha congelante.~El aviso previo de Multidisparo solo muestra texto.",
    "Rilevamento migliorato di Tiro Multiplo e Freccia Congelante.~Il preavviso di Tiro Multiplo è solo testuale.",
    "Melhorada a detecção de Tiro Múltiplo e Flecha Congelante.~O aviso antecipado de Tiro Múltiplo é apenas em texto.",
    "Улучшено распознавание залпа и замораживающей стрелы.~Предупреждение о залпе выводится только текстом.",
    "일제 사격과 빙결 화살 감지를 개선했습니다.~일제 사격 사전 알림은 문자로만 표시됩니다."
 },"|")}
    },
    ClassVoice={
{1271,"2026/12/28",table.concat({
    "Chat TTS detects the Windows MangUI TTS engine and shows playback status.","聊天TTS支持识别 Windows 版 MangUI TTS 引擎并显示播放状态。","聊天TTS支援辨識 Windows 版 MangUI TTS 引擎並顯示播放狀態。","Chat erkennt MangUI TTS für Windows und zeigt den Wiedergabestatus.","Le chat détecte MangUI TTS sous Windows et indique l’état de lecture.","El chat detecta MangUI TTS para Windows y muestra el estado de reproducción.","La chat rileva MangUI TTS per Windows e mostra lo stato audio.","O chat detecta MangUI TTS no Windows e mostra o estado de reprodução.","Чат определяет MangUI TTS для Windows и показывает статус воспроизведения.","Windows용 MangUI TTS를 감지하고 재생 상태를 표시합니다."
 },"|")},
{1270,"2026/12/28",table.concat({
    "Chat TTS now defaults to Current race. Skyborne shares Blood Elf voices on Forever.","聊天TTS默认选择「当前种族」。无限服 Skyborne 与血精灵共用男女音色。","聊天TTS預設選擇「目前種族」。無限服 Skyborne 與血精靈共用男女音色。","Die Chat-Sprachausgabe verwendet standardmäßig das aktuelle Volk. Skyborne nutzen auf Forever Blutelfenstimmen.","La lecture du chat utilise la race actuelle par défaut. Les Skyborne partagent les voix des elfes de sang sur Forever.","La lectura del chat usa la raza actual por defecto. Los Skyborne comparten las voces de elfo de sangre en Forever.","La lettura della chat usa la razza attuale. Su Forever gli Skyborne usano le voci degli Elfi del Sangue.","A leitura do chat usa a raça atual por padrão. Skyborne usam as vozes dos elfos sangrentos no Forever.","По умолчанию чат использует текущую расу. На Forever Skyborne используют голоса эльфов крови.","채팅 음성 변환의 기본값은 현재 종족입니다. Forever에서 Skyborne은 블러드 엘프 음성을 사용합니다."
 },"|")},
{1269,"2026/12/28",table.concat({
    "Fixed overlapping text in the Chat TTS fallback voice dropdown.",
    "修复聊天TTS中「备用音色」标题与选中音色文字重叠的问题。",
    "修正聊天TTS中「備用音色」標題與所選音色文字重疊的問題。",
    "Überlappenden Text bei der Ersatzstimme der Chat-Sprachausgabe korrigiert.",
    "Correction du chevauchement du texte dans le menu de la voix de secours du chat.",
    "Se corrigió el texto superpuesto en el selector de voz alternativa del chat.",
    "Corretto il testo sovrapposto nel menu della voce di riserva della chat.",
    "Corrigida a sobreposição de texto no seletor de voz alternativa do chat.",
    "Исправлено наложение текста в меню выбора запасного голоса для чата.",
    "채팅 음성 변환의 기본 음성 메뉴에서 글자가 겹치는 문제를 수정했습니다."
 },"|")},
{1268,"2026/12/28",table.concat({
    "Chat TTS reads 12 channels with 30 local voices. Adjust speed from 0.8 to 1.5. Requires MangUI Chat TTS.",
    "新增聊天TTS，默认朗读 12 个频道，支持 30 种本地音色和 0.8 至 1.5 倍语速。需运行 MangUI Chat TTS 服务。",
    "新增聊天TTS，預設朗讀 12 個頻道，支援 30 種本機音色和 0.8 至 1.5 倍語速。需執行 MangUI Chat TTS。",
    "Chat-Sprachausgabe für 12 Kanäle mit 30 Stimmen und Tempo 0,8 bis 1,5. Benötigt MangUI Chat TTS.",
    "Lecture de 12 canaux avec 30 voix et un débit de 0,8 à 1,5. Nécessite MangUI Chat TTS.",
    "Lectura de 12 canales con 30 voces y velocidad de 0,8 a 1,5. Requiere MangUI Chat TTS.",
    "Lettura di 12 canali con 30 voci e velocità da 0,8 a 1,5. Richiede MangUI Chat TTS.",
    "Leitura de 12 canais com 30 vozes e velocidade de 0,8 a 1,5. Requer MangUI Chat TTS.",
    "Озвучка 12 каналов, 30 голосов, скорость от 0,8 до 1,5. Требуется MangUI Chat TTS.",
    "채팅 12개 채널과 음성 30종, 속도 0.8~1.5배를 지원합니다. MangUI Chat TTS가 필요합니다."
 },"|")},
{1267,"2026/12/28",table.concat({
    "Moved Voice Enhancement from Utilities to Voice and renamed the overview row to Voice module. Existing voice settings are retained.",
    "人声增强由辅助移至语音。总览改为「语音模块」，保留原有人声设置。",
    "人聲增強由輔助移至語音。總覽改為「語音模組」，保留原有人聲設定。",
    "Die Kampfsprachen wurden von den Hilfsfunktionen zu Stimmen verschoben. Einstellungen bleiben erhalten.",
    "Les voix de combat passent des utilitaires au module vocal. Les réglages sont conservés.",
    "Las voces de combate pasan de Utilidades a Voz. Los ajustes se conservan.",
    "Le voci di combattimento passano da Utilità a Voce. Le impostazioni vengono conservate.",
    "As vozes de combate passam de Utilitários para Voz. As configurações são preservadas.",
    "Боевые голоса перенесены из утилит в модуль озвучки. Настройки сохранены.",
    "전투 음성 강화가 보조에서 음성으로 이동합니다. 기존 설정은 유지됩니다."
 },"|")},
{1266,"2026/12/25",table.concat({
    "Fixed general buff voice alerts in combat on Forever and prevented delayed announcements after combat.",
    "修复无限服战斗中通用增益语音漏播，避免脱战后补播。",
    "修正無限服戰鬥中通用增益語音漏播，避免脫離戰鬥後補播。",
    "Die allgemeinen Sprachhinweise für Stärkungszauber auf Forever werden jetzt im Kampf ausgelöst und nach dem Kampf nicht nachgeholt.",
    "Les alertes vocales d’amélioration sur Forever se déclenchent désormais en combat sans lecture tardive après le combat.",
    "Se han corregido los avisos de voz de beneficios en combate en Forever y se ha evitado su reproducción tardía al salir del combate.",
    "Corretti gli avvisi vocali dei benefici in combattimento su Forever e rimossa la riproduzione tardiva a fine combattimento.",
    "Corrigidos os avisos de voz de benefícios em combate no Forever e evitada a reprodução tardia após o combate.",
    "Исправлены голосовые оповещения о положительных эффектах в бою на Forever. После боя пропущенные оповещения не воспроизводятся.",
    "Forever에서 전투 중 일반 강화 효과 음성 알림이 누락되거나 전투 종료 후 뒤늦게 재생되는 문제를 수정했습니다."
 },"|")},
{1265,"2026/12/25",table.concat({
    "Added male gnome and draenei voices in English and Chinese for boss and class alerts on Forever. Choose a voice independently for each module.",
    "无限服首领预警和职业语音新增侏儒男声与德莱尼男声，支持中英文。两个模块可独立选择音色。",
    "無限服首領預警和職業語音新增地精男聲與德萊尼男聲，支援中英文。兩個模組可獨立選擇音色。",
    "Auf Forever gibt es für Boss- und Klassenwarnungen neue männliche Gnomen- und Draeneistimmen auf Englisch und Chinesisch. Die Stimme lässt sich für jedes Modul separat wählen.",
    "Sur Forever, les alertes de boss et de classe proposent des voix masculines de gnome et de draeneï en anglais et en chinois. Chaque module a son propre choix de voix.",
    "En Forever, los avisos de jefe y clase incluyen voces masculinas de gnomo y draenei en inglés y chino. Elige la voz de cada módulo por separado.",
    "Su Forever, gli avvisi dei boss e di classe offrono voci maschili di gnomo e draenei in inglese e cinese. Ogni modulo ha una scelta indipendente.",
    "No Forever, os alertas de chefe e classe ganharam vozes masculinas de gnomo e draenei em inglês e chinês. Escolha a voz de cada módulo separadamente.",
    "На Forever добавлены мужские голоса гнома и дренея на английском и китайском для оповещений о боссах и классовых умениях. Голос выбирается отдельно для каждого модуля.",
    "Forever의 우두머리 및 직업 알림에 영어와 중국어 노움 남성 및 드레나이 남성 음성을 추가했습니다. 모듈별로 음성을 선택할 수 있습니다."
 },"|")},
{1264,"2026/12/25",table.concat({
    "Forever adds general and nine-class voice alerts for casts, buffs, cooldowns and victories. Each page and cue can be toggled separately.~Class skills with base cooldowns of at least 30 seconds pair cast and ready alerts. New entries default to enabled. Improved combat cooldown and Crusader detection.~Added the female blood elf voice alongside the female gnome voice for English and Chinese alerts.",
    "无限服新增通用和九职业语音，播报施法、增益、冷却就绪和副本胜利。页面和单项可独立开关。~基础冷却至少 30 秒的职业技能按施法和就绪成对排列，新增项目默认开启。改善战斗中冷却和十字军识别。~新增血精灵女声，通用和职业语音可选侏儒或血精灵女声，支持中英文。",
    "無限服新增通用和九職業語音，播報施法、增益、冷卻就緒和副本勝利。頁面和單項可獨立開關。~基礎冷卻至少 30 秒的職業技能依施法和就緒成對排列，新增項目預設開啟。改善戰鬥中冷卻和十字軍識別。~新增血精靈女聲，通用和職業語音可選地精或血精靈女聲，支援中英文。",
    "Forever bietet allgemeine Ansagen und Ansagen für neun Klassen zu Zaubern, Stärkungen, Abklingzeiten und Siegen. Seiten und Hinweise sind einzeln schaltbar.~Klassenfähigkeiten ab 30 Sekunden Grundabklingzeit haben Ansagen für Wirken und Bereitschaft. Neue Einträge sind aktiv. Abklingzeiten und Kreuzfahrer werden im Kampf besser erkannt.~Für englische und chinesische Ansagen steht neben der Gnomenstimme eine Blutelfenstimme zur Wahl.",
    "Forever ajoute des annonces générales et pour neuf classes, avec sorts, améliorations, recharges et victoires. Chaque page et alerte se règle séparément.~Les compétences à recharge de base d’au moins 30 secondes ont deux annonces. Les nouvelles entrées sont activées. Détection améliorée des recharges et de Croisé en combat.~Les alertes en anglais et en chinois proposent désormais une voix d’elfe de sang en plus de la voix de gnome.",
    "Forever añade voces generales y para nueve clases con lanzamientos, beneficios, reutilizaciones y victorias. Cada página y aviso se activa por separado.~Las habilidades con reutilización base de al menos 30 segundos tienen avisos de lanzamiento y disponibilidad. Las nuevas entradas están activas. Mejor detección de Cruzado y reutilizaciones en combate.~Los avisos en inglés y chino permiten elegir entre las voces de gnoma y elfa de sangre.",
    "Forever aggiunge avvisi generali e per nove classi su lanci, benefici, recuperi e vittorie. Pagine e avvisi sono indipendenti.~Le abilità con recupero base di almeno 30 secondi hanno avvisi di lancio e disponibilità. Le nuove voci sono attive. Migliorato il rilevamento di Crociato e recuperi in combattimento.~Gli avvisi in inglese e cinese offrono le voci di gnoma ed elfa del sangue.",
    "Forever adiciona vozes gerais e de nove classes para lançamentos, benefícios, recargas e vitórias. Páginas e avisos são independentes.~Habilidades com recarga base de pelo menos 30 segundos têm avisos de uso e disponibilidade. Novos itens vêm ativos. Melhor detecção de Cruzado e recargas em combate.~Os avisos em inglês e chinês oferecem as vozes de gnoma e elfa sangrenta.",
    "На Forever добавлены общие и классовые голоса для девяти классов, заклинаний, усилений, восстановления и побед. Страницы и сигналы включаются отдельно.~Для умений с восстановлением от 30 секунд добавлены парные сигналы применения и готовности. Новые пункты включены. Улучшено отслеживание восстановления и Рыцаря в бою.~Для английских и китайских оповещений добавлен женский голос эльфийки крови.",
    "Forever에 공통 및 9개 직업 음성 알림을 추가했습니다. 시전, 강화 효과, 재사용 대기시간과 승리를 페이지별, 항목별로 설정할 수 있습니다.~기본 재사용 대기시간이 30초 이상인 기술은 시전과 준비 알림이 한 쌍이며 새 항목은 기본 활성화됩니다. 전투 중 재사용 대기시간과 성전사 감지를 개선했습니다.~영어와 중국어 알림에 노움 여성 음성 외에 블러드 엘프 여성 음성을 추가했습니다."
 },"|")},
{1263,"2026/12/25",table.concat({
    "Updated the add-on list description and setup instructions.",
    "更新插件列表中的功能说明和设置入口。",
    "更新插件列表中的功能說明和設定入口。",
    "Beschreibung und Einrichtungshinweise in der Add-on-Liste aktualisiert.",
    "Description et instructions de configuration mises à jour dans la liste des extensions.",
    "Se actualizaron la descripción y las instrucciones de configuración en la lista de accesorios.",
    "Descrizione e istruzioni di configurazione aggiornate nell’elenco degli addon.",
    "Descrição e instruções de configuração atualizadas na lista de addons.",
    "Обновлены описание и инструкции по настройке в списке модификаций.",
    "애드온 목록의 기능 설명과 설정 안내를 업데이트했습니다."
 },"|")},
{1262,"2026/12/24",table.concat({
    "The General and Class voice pages now show a voice selector label above the dropdown.",
    "通用和职业语音页面移除重复标题，在下拉框上方显示「音色选择」。",
    "通用和職業語音頁面移除重複標題，在下拉選單上方顯示「音色選擇」。",
    "Die Seiten für allgemeine und Klassenansagen zeigen die Stimmenauswahl über dem Menü.",
    "Les pages de voix générales et de classe affichent le choix de la voix au-dessus du menu.",
    "Las páginas de voz general y de clase muestran la selección de voz encima del menú.",
    "Le pagine delle voci generali e di classe mostrano la selezione della voce sopra il menu.",
    "As páginas de voz geral e de classe mostram a seleção de voz acima do menu.",
    "На страницах общих и классовых оповещений над меню появилась подпись выбора голоса.",
    "공통 및 직업별 음성 화면에서 선택 메뉴 위에 음성 선택 항목을 표시합니다."
 },"|")},
{1261,"2026/12/24",table.concat({
    "Added the female blood elf voice alongside the female gnome voice for English and Chinese alerts.",
    "新增血精灵女声，通用和职业语音可选侏儒或血精灵女声，支持中英文。",
    "新增血精靈女聲，通用和職業語音可選地精或血精靈女聲，支援中英文。",
    "Für englische und chinesische Ansagen steht neben der Gnomenstimme eine Blutelfenstimme zur Wahl.",
    "Les alertes en anglais et en chinois proposent désormais une voix d’elfe de sang en plus de la voix de gnome.",
    "Los avisos en inglés y chino permiten elegir entre las voces de gnoma y elfa de sangre.",
    "Gli avvisi in inglese e cinese offrono le voci di gnoma ed elfa del sangue.",
    "Os avisos em inglês e chinês oferecem as vozes de gnoma e elfa sangrenta.",
    "Для английских и китайских оповещений добавлен женский голос эльфийки крови.",
    "영어와 중국어 알림에 노움 여성 음성 외에 블러드 엘프 여성 음성을 추가했습니다."
 },"|")}
    },
}
M.ReleaseNotes={titles=titles,locales=locales,releases=releases,modules=modules}

function M.ReleaseNotes.Attach(editor,hasModules)
    local W,window=M.Widgets,editor.window
    local selected,showAll
    local dismiss=CreateFrame("Button",nil,window)
    dismiss:SetAllPoints(UIParent)
    dismiss:SetFrameStrata("FULLSCREEN_DIALOG")
    dismiss:SetFrameLevel(1)
    dismiss:RegisterForClicks("AnyDown")
    dismiss:Hide()
    local panel=W.Panel(window)
    panel:SetClampedToScreen(true)
    panel:SetSize(460,385)
    panel:SetFrameStrata("FULLSCREEN_DIALOG")
    panel:SetFrameLevel(10)
    panel:SetBackdropColor(.075,.065,.06,.99)
    panel:SetBackdropBorderColor(.65,.49,.29,1)
    panel:EnableMouse(true)
    panel:Hide()

    local title=W.Label(panel,"",15)
    title:SetPoint("TOPLEFT",14,-12)
    title:SetTextColor(1,.82,.28)
    local history=W.Button(panel,"MangUI",126,function()
        showAll=not showAll
    end)
    history:SetPoint("TOPRIGHT",-12,-7)
    W.SetControlTooltip(history,function()return history.localeSource end,"更新日志")
    local scroll,body=W.Scroll(panel)
    scroll:SetPoint("TOPLEFT",12,-38)
    scroll:SetPoint("BOTTOMRIGHT",-32,12)
    body:SetWidth(416)
    local rows={}
    local headingGap,paragraphGap,lineGap=10,8,3
    local bulletIndent=16
    local language,renderedNotes
    local pinned,away=false,0
    local function Populate()
        local index=locales[M:EffectiveLanguage()] or 1
        local notes=showAll and releases or modules[selected.key]
        if language==index and renderedNotes==notes then return end
        title:SetText((showAll and "MangUI" or M:T(selected.title)).." · "..titles[index])
        M:FitLocaleText(title,294,10)
        history:SetText(showAll and selected.title or "MangUI")
        local y=0
        for i,release in ipairs(notes) do
            local row=rows[i]
            if not row then
                row={version=W.Label(body,"",13),date=W.Label(body,"",13),paragraphs={}}
                row.version:SetTextColor(1,.82,.32)
                row.date:SetTextColor(.68,.68,.68)
                rows[i]=row
            end
            local version,date,summary=unpack(release,1,3)
            local translation=1
            local first
            for entry in summary:gmatch("[^|]+") do
                first=first or entry
                if translation==index then first=entry;break end
                translation=translation+1
            end
            row.version:Show()
            row.date:Show()
            row.version:ClearAllPoints()
            row.version:SetPoint("TOPLEFT",2,-y)
            row.version:SetText(("v%d"):format(version))
            row.date:ClearAllPoints()
            row.date:SetPoint("LEFT",row.version,"RIGHT",6,0)
            row.date:SetText(date)
            y=y+math.max(row.version:GetStringHeight(),row.date:GetStringHeight())+headingGap
            local count=0
            for paragraph in (first or ""):gmatch("[^~]+") do
                count=count+1
                local part=row.paragraphs[count]
                if not part then
                    part={dot=W.Label(body,"·",12),text=W.Label(body,"",12)}
                    part.text:SetWidth(410-bulletIndent)
                    part.text:SetWordWrap(true)
                    part.text:SetSpacing(lineGap)
                    row.paragraphs[count]=part
                end
                part.dot:ClearAllPoints()
                part.dot:SetPoint("TOPLEFT",2,-y)
                part.text:ClearAllPoints()
                part.text:SetPoint("TOPLEFT",2+bulletIndent,-y)
                part.text:SetText(paragraph)
                part.dot:Show()
                part.text:Show()
                y=y+part.text:GetStringHeight()+paragraphGap
            end
            for j=count+1,#row.paragraphs do
                row.paragraphs[j].dot:Hide()
                row.paragraphs[j].text:Hide()
            end
            y=y+12
        end
        for i=#notes+1,#rows do
            local row=rows[i]
            row.version:Hide()
            row.date:Hide()
            for _,part in ipairs(row.paragraphs) do
                part.dot:Hide()
                part.text:Hide()
            end
        end
        body:SetHeight(math.max(1,y))
        scroll:SetVerticalScroll(0)
        language,renderedNotes=index,notes
    end
    local function Open(row)
        away=0
        if selected~=row then
            selected,showAll=row,row.key=="Core"
            history:SetShown(not showAll)
            panel:ClearAllPoints()
            if hasModules then panel:SetPoint("BOTTOMRIGHT",row.log,"TOPRIGHT",0,3)
            else panel:SetPoint("TOPRIGHT",row.log,"BOTTOMRIGHT",0,-3) end
        end
        dismiss:SetShown(pinned)
        panel:Show()
        Populate()
    end
    local function Close()
        pinned,selected,showAll=false,nil,false
        panel:Hide()
        dismiss:Hide()
    end
    dismiss:SetScript("OnClick",Close)
    for _,row in ipairs(editor.packageRows) do
        local button=CreateFrame("Button",nil,row)
        row.log=button
        button:SetSize(28,27)
        button:SetPoint("RIGHT",-183,0)
        button:SetFrameLevel(row:GetFrameLevel()+1)
        local icon=button:CreateTexture(nil,"ARTWORK")
        icon:SetPoint("CENTER")
        icon:SetSize(22,22)
        icon:SetTexture("Interface\\Icons\\INV_Scroll_03")
        local ring=button:CreateTexture(nil,"OVERLAY")
        ring:SetAllPoints(icon)
        ring:SetTexture(M:TextureFile(icon:GetTexture()))
        ring:SetBlendMode("ADD")
        ring:SetAlpha(0)
        button:SetScript("OnEnter",function()
            ring:SetAlpha(.25)
            if not pinned then Open(row) end
        end)
        button:SetScript("OnLeave",function()ring:SetAlpha(0)end)
        button:SetScript("OnClick",function()
            if pinned and selected==row then Close()
            else pinned=true;Open(row) end
        end)
        W.SetControlTooltip(button,"更新日志",function()return M:T(row.title)end)
    end
    panel:SetScript("OnUpdate",function(self,elapsed)
        if not selected then return end
        Populate()
        if pinned or selected.log:IsMouseOver() or self:IsMouseOver() then away=0;return end
        away=away+elapsed
        if away>.35 then Close() end
    end)
    editor.modePanel:HookScript("OnHide",Close)
    window:HookScript("OnHide",Close)
end
