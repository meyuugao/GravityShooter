from docx import Document
from docx.shared import Cm, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_TAB_ALIGNMENT, WD_TAB_LEADER
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from pathlib import Path
from io import BytesIO
from PIL import Image

ROOT=Path('.')
OUT=Path('documentation/Gravity_Shooter_Командный_отчет.docx')
OUT.parent.mkdir(parents=True, exist_ok=True)
ivan=Document(ROOT/'Отчёт.docx')
amelia=Document(ROOT/'Отчет_Gravity_Shooter_Амелия.docx')
egor=Document(ROOT/'Отчет_Gravity_Shooter_Егор.docx')
doc=Document()
sec=doc.sections[0]
sec.page_width=Cm(21); sec.page_height=Cm(29.7)
sec.top_margin=Cm(2); sec.bottom_margin=Cm(2); sec.left_margin=Cm(3); sec.right_margin=Cm(1.5)
sec.header_distance=Cm(.8); sec.footer_distance=Cm(.8)
normal=doc.styles['Normal']
normal.font.name='Times New Roman'; normal.font.size=Pt(12); normal.font.bold=False; normal.font.italic=False
normal._element.rPr.rFonts.set(qn('w:eastAsia'),'Times New Roman')
normal.paragraph_format.alignment=WD_ALIGN_PARAGRAPH.LEFT
normal.paragraph_format.first_line_indent=Cm(1.25)
normal.paragraph_format.space_after=Pt(5); normal.paragraph_format.line_spacing=1.5
for name,size in [('Heading 1',16),('Heading 2',14)]:
    st=doc.styles[name]; st.font.name='Times New Roman'; st.font.size=Pt(size); st.font.bold=True; st.font.italic=False; st.font.color.rgb=RGBColor(0,0,0)
    st._element.rPr.rFonts.set(qn('w:eastAsia'),'Times New Roman')
    st.paragraph_format.alignment=WD_ALIGN_PARAGRAPH.LEFT; st.paragraph_format.first_line_indent=Cm(0)
    st.paragraph_format.space_before=Pt(12 if size==16 else 8); st.paragraph_format.space_after=Pt(6); st.paragraph_format.keep_with_next=True
f=sec.footer.paragraphs[0]; f.alignment=WD_ALIGN_PARAGRAPH.CENTER
rr=f.add_run(); rr.font.name='Times New Roman'; rr.font.size=Pt(10)
fld=OxmlElement('w:fldSimple'); fld.set(qn('w:instr'),'PAGE'); rr._r.addnext(fld)

def font(run,size=12,bold=False,italic=False):
    run.font.name='Times New Roman'; run.font.size=Pt(size); run.font.bold=bold; run.font.italic=italic
    run._element.get_or_add_rPr().rFonts.set(qn('w:eastAsia'),'Times New Roman')
def para(text,indent=True,align=WD_ALIGN_PARAGRAPH.LEFT,size=12,bold=False):
    p=doc.add_paragraph(); p.alignment=align
    p.paragraph_format.first_line_indent=Cm(1.25) if indent else Cm(0)
    p.paragraph_format.line_spacing=1.5; p.paragraph_format.space_after=Pt(5)
    font(p.add_run(text),size,bold); return p
def h(text,level=1):
    p=doc.add_paragraph(style='Heading 1' if level==1 else 'Heading 2')
    font(p.add_run(text),16 if level==1 else 14,True); return p
def bullet(text):
    p=doc.add_paragraph(); p.paragraph_format.left_indent=Cm(.8); p.paragraph_format.first_line_indent=Cm(-.45); p.paragraph_format.line_spacing=1.5; p.paragraph_format.space_after=Pt(3)
    font(p.add_run('•  '+text)); return p
def caption(text):
    p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.first_line_indent=Cm(0); p.paragraph_format.space_before=Pt(2); p.paragraph_format.space_after=Pt(8)
    font(p.add_run(text),11); return p
def addp(src,i,maxw=15,maxh=8):
    sp=src.paragraphs[i]; blips=sp._p.xpath('.//a:blip')
    if blips:
        p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.first_line_indent=Cm(0); p.paragraph_format.space_before=Pt(3); p.paragraph_format.space_after=Pt(2)
        for b in blips:
            rid=b.get(qn('r:embed'))
            if not rid: continue
            blob=src.part.related_parts[rid].blob
            try:
                im=Image.open(BytesIO(blob)); w,h0=im.size; aspect=w/h0
                limit=maxw/len(blips) if len(blips)>1 else maxw
                target=min(limit,maxh*aspect)
                p.add_run().add_picture(BytesIO(blob),width=Cm(target))
            except Exception: pass
        return
    text=sp.text.strip()
    if not text or sp.style.name.startswith('Heading') or text.startswith('[ВСТАВИТЬ СКРИНШОТ'): return
    if text.startswith('Рисунок'): caption(text); return
    para(text)
def rng(src,a,b,skip=(),replace=None):
    replace=replace or {}
    for i in range(a,b+1):
        if i in skip: continue
        if i in replace: para(replace[i]); continue
        addp(src,i)
def table(src,index,title=None):
    if title: caption(title)
    t=src.tables[index]; nt=doc.add_table(rows=len(t.rows),cols=len(t.columns)); nt.alignment=WD_TABLE_ALIGNMENT.CENTER; nt.autofit=True
    for ri,row in enumerate(t.rows):
        for ci,c in enumerate(row.cells):
            nc=nt.cell(ri,ci); nc.text=''; nc.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER
            p=nc.paragraphs[0]; p.alignment=WD_ALIGN_PARAGRAPH.LEFT; p.paragraph_format.first_line_indent=Cm(0); p.paragraph_format.space_after=Pt(1); p.paragraph_format.line_spacing=1
            font(p.add_run(c.text.replace('\n','; ')),10.5)
    borders=OxmlElement('w:tblBorders')
    for edge in ('top','left','bottom','right','insideH','insideV'):
        e=OxmlElement('w:'+edge); e.set(qn('w:val'),'single'); e.set(qn('w:sz'),'4'); e.set(qn('w:color'),'808080'); borders.append(e)
    nt._tbl.tblPr.append(borders); doc.add_paragraph()

# Cover
for _ in range(2): doc.add_paragraph()
para('ПИСЬМЕННЫЙ ОТЧЁТ',False,WD_ALIGN_PARAGRAPH.CENTER,16,True)
para('по итоговому экзаменационному проекту\n«Прикладное программирование»',False,WD_ALIGN_PARAGRAPH.CENTER,14)
for _ in range(2): doc.add_paragraph()
para('ТЕМА ПРОЕКТА',False,WD_ALIGN_PARAGRAPH.CENTER,14,True)
para('Gravity Shooter',False,WD_ALIGN_PARAGRAPH.CENTER,22,True)
para('Аркадный раннер с элементами шутера\nв среде Processing (Java Mode)',False,WD_ALIGN_PARAGRAPH.CENTER,14)
for _ in range(3): doc.add_paragraph()
for s in ['Выполнили: Гонин Иван, Вольф Амелия, Герасев Егор','Группа: «Связь»','Роли в команде: игровая логика и архитектура; интерфейс и прогрессия; сценарий, графика, анимация и звук','Преподаватель: Каримов Достон Райимович']:
    p=para(s,False); p.paragraph_format.left_indent=Cm(1.5); p.paragraph_format.space_after=Pt(7)
for _ in range(3): doc.add_paragraph()
para('2026 г.',False,WD_ALIGN_PARAGRAPH.CENTER)
doc.add_page_break()

# Contents
h('Содержание')
items=['Введение','1. Концепция проекта и игровой сценарий','2. Архитектура приложения и игровой цикл','3. Физика и управление персонажем','4. Игровой мир, генерация объектов и столкновения','5. Боевая система, бонусы и постоянная прогрессия','6. Пользовательский интерфейс, HUD и настройки','7. Визуальная составляющая, анимация и звук','8. Интеграция компонентов и командная работа','9. Проверка работоспособности и тестирование','10. Индивидуальный вклад участников','Заключение','Список источников','Приложения']
pages=['3','4','7','10','11','13','17','20','27','28','32','34','35','36']
for item,page in zip(items,pages):
    p=doc.add_paragraph(); p.paragraph_format.first_line_indent=Cm(0); p.paragraph_format.left_indent=Cm(.5 if item[:1].isdigit() else 0); p.paragraph_format.space_after=Pt(5); p.paragraph_format.line_spacing=1.15
    p.paragraph_format.tab_stops.add_tab_stop(Cm(16.2),WD_TAB_ALIGNMENT.RIGHT,WD_TAB_LEADER.DOTS)
    font(p.add_run(item+'\t'+page),12)
doc.add_page_break()

# Introduction
h('Введение')
para('Итоговый проект по дисциплине «Прикладное программирование» — разработка игры Gravity Shooter в среде Processing в режиме Java Mode. Проект представляет собой двумерный аркадный раннер-платформер с элементами шутера. Игрок управляет персонажем-инженером на орбитальной станции: перемещается по игровой дорожке, прыгает и приседает, переключает направление гравитации, стреляет по противникам и избегает препятствий.')
para('Техническое направление команды включало разработку основных игровых механик, алгоритмов, архитектуры и связей между компонентами, применение принципов объектно-ориентированного программирования, ревью изменений и интеграцию кода. На начальном этапе была заложена основа игрового цикла и физическая модель персонажа; затем развивались игровой мир, генерация препятствий, поведение противников, стрельба, обработка урона и динамическая сложность. На завершающем этапе была проведена архитектурная переработка.')
para('Пользовательское направление охватывало HUD, экраны и навигацию, настройки, масштабирование интерфейса, бонусы, магазин и достижения. Художественное направление включало визуальную концепцию, графические ресурсы, анимации, звуковое оформление, сценарий и лор, а также тестирование игрового опыта.')
para('Цель общего проекта — создать законченную игровую систему, в которой управление, физика, генерация объектов, бой, интерфейс, сохранение прогресса и художественное оформление работают согласованно. В отчёте сначала описаны общие принципы и техническое ядро, затем пользовательский и художественный слои, командная интеграция и результаты проверки.')

# 1 Concept
h('1. Концепция проекта и игровой сценарий')
rng(ivan,67,70)
rng(egor,39,48)
rng(amelia,83,88)
addp(amelia,89); addp(amelia,90)

# 2 Architecture
h('2. Архитектура приложения и игровой цикл')
rng(ivan,94,96)
rng(ivan,160,172,replace={
168:'При переработке зависимостей ставилась задача не передавать всем подсистемам весь объект GravityShooter. Вместо этого компоненты получают PApplet и только необходимые данные: логические размеры сцены, ссылки на используемые игровые объекты и сервисы. Связь дронов с World в финальной архитектуре оставлена осознанно, поскольку её разрыв потребовал бы дополнительного слоя взаимодействия без достаточной пользы для масштаба проекта.',
170:'В ходе финальной чистки был ограничен прямой доступ к изменяемым полям. Состояние сущностей и геометрия препятствий стали доступны через методы, а зависимости, задаваемые один раз при создании объекта, оформлялись как private final. Для коллекций и массивов кадров анимации использовались защищённые методы доступа; при необходимости наружу возвращались копии массивов.',
})
rng(amelia,93,97)
rng(amelia,170,173)
para('В итоговой структуре важно различать логические компоненты Processing-скетча и отдельные файлы PDE. UI.pde содержит функции и методы отрисовки экранов; UIController обрабатывает действия и переходы. Это не два экземпляра одного интерфейса, а представление и контроллер с разными обязанностями.')

# 3 Physics
h('3. Физика и управление персонажем')
rng(ivan,128,132)
addp(ivan,133); addp(ivan,136)

# 4 World
h('4. Игровой мир, генерация объектов и столкновения')
rng(ivan,138,142)
addp(ivan,134); addp(ivan,135)
para('В актуальной версии World сохраняет владение коллекциями и координирует порядок обновления, столкновений, очистки и отрисовки. WorldSpawner создаёт объекты и отвечает за генерацию; CollisionSystem обрабатывает контакты игрока с объектами мира; CombatSystem ведёт снаряды и попадания. Коллекции остаются частью World и передаются системам для работы, а не становятся независимыми владельцами состояния.')

# 5 Combat, buffs, progression
h('5. Боевая система, бонусы и постоянная прогрессия')
rng(ivan,152,156,replace={
154:'Отдельной задачей стала унификация обработки урона. Изначально повреждения могли возникать в разных частях логики: при контакте со стеной, дроном или пулей. Получение урона было сведено к единому пути, через который запускались звук удара, временная неуязвимость и эффект замедления.',
155:'Также была исправлена зависимость начисления очков и дистанции от количества кадров. Значения стали рассчитываться на основе времени. Была устранена и повторная обработка уже уничтоженного дрона: такой объект становился безвредным и не мог повторно инициировать награду за убийство.'
})
rng(amelia,129,134)
rng(amelia,141,144)
para('В актуальной реализации появление усилений не привязано к числу завершённых забегов: механика постепенного открытия бонусов по попыткам удалена. Во время забега World планирует появление подбираемого предмета по временному интервалу, после чего WorldSpawner выбирает один из доступных типов: аптечку, тройной выстрел или замедление времени. Это описание соответствует текущему коду, а не более ранней редакции отчёта.')
rng(amelia,155,159,replace={155:'В магазине доступны стандартный и уникальный скины. Уникальный скин стоит 1500 монет. Progression.buyOrSelectSkin() проверяет баланс, списывает стоимость при первой покупке, сохраняет факт владения и выбранный вариант. Выбранный скин применяется к Player при создании персонажа.'})
para('Progression реализован как singleton и хранит постоянные данные: монеты, лучший результат бесконечного режима, доступность этого режима, выбранный и приобретённый скины, последнюю концовку и достижения. Данные сохраняются в data/progress.json. Завершение сюжетного режима открывает бесконечный режим; завершение бесконечного забега обновляет рекорд и начисляет валюту.')
para('Тройной выстрел на время добавляет к основному выстрелу два дополнительных снаряда. Замедление временно уменьшает скорость мира, а аптечка восстанавливает одну жизнь, не превышая максимальное здоровье персонажа. Временные эффекты имеют ограниченную длительность и отображаются в HUD.')
for i in (147,148,149,150,151): addp(amelia,i,14,5)
addp(amelia,153); addp(amelia,165)

# 6 UI
h('6. Пользовательский интерфейс, HUD и настройки')
rng(amelia,93,97)
for i in (98,99,100): addp(amelia,i)
rng(amelia,106,111)
for i in (112,113): addp(amelia,i)
rng(amelia,116,120)
for i in (122,123,124): addp(amelia,i)
rng(amelia,177,179)

# 7 Art/audio
h('7. Визуальная составляющая, анимация и звук')
rng(egor,51,55); addp(egor,49)
rng(egor,59,64); addp(egor,56)
rng(egor,67,76); addp(egor,65)
rng(egor,79,83); rng(egor,85,90); rng(egor,96,99)

# 8 Integration/team
h('8. Интеграция компонентов и командная работа')
rng(ivan,179,181,replace={
179:'Проект создавался командой из трёх человек. Основная зона ответственности Ивана — игровая физика, управление персонажем, логика препятствий и взаимодействий, боевые механики, архитектурная переработка и интеграция систем. Амелия отвечала за интерфейс, HUD, меню, настройки, сюжетную подачу, постоянную прогрессию, магазин и достижения. Егор отвечал за анимации, аудиовизуальные эффекты и значительную часть звуковых и графических ресурсов.',
180:'В течение части разработки отдельные изменения вносились с использованием Git-аккаунта Амелии. Поэтому автор коммита в истории репозитория не всегда совпадает с фактическим исполнителем изменений. При описании личного вклада учитывалось содержание реализованных компонентов, а не только имя автора коммита. Функции участников разделены по фактическим направлениям ответственности.',
181:'Взаимодействие в команде было необходимо прежде всего на границах подсистем. Игровая логика согласовывалась с визуальной частью, анимациями и звуком; интерфейс отображал реальные состояния забега; система прогресса получала корректные результаты завершения игры. При интеграции учитывались эти контракты, а структура игровых компонентов уточнялась так, чтобы они могли работать совместно без прямой зависимости каждого класса от главного скетча.'
})
rng(egor,115,117)
para('При интеграции учитывались контракты между подсистемами. HUD считывает состояние Player и RunState, не изменяя его; UIController передаёт действия GameController, GameSettings и Progression; игровые объекты используют подготовленные GameAssets и Animator; Audio предоставляет единый интерфейс воспроизведения музыки и эффектов. Такое разделение позволяет изменять визуальные материалы или экранные элементы без переноса их логики в игровое ядро.')

# 9 Testing
h('9. Проверка работоспособности и тестирование')
rng(ivan,183,184)
rng(amelia,177,179)
rng(egor,101,109,replace={
101:'Художественное тестирование было направлено прежде всего на качество визуального и звукового оформления и удобство восприятия. Проверялись читаемость персонажа и препятствий, заметность эффектов, соответствие звуков игровым событиям, отсутствие лишнего визуального движения и общее ощущение темпа.',
})
para('Проверка исходного кода и описанных сценариев не равнозначна автоматизированному модульному тестированию. В проекте основная проверка выполнялась вручную в запущенной игре: оценивались переходы экранов, корректность игровых действий, сохранение настроек и прогресса, читаемость визуальных сигналов и согласованность звука. Автоматизированный набор тестов в текущей версии отсутствует.')
table(ivan,0,'Таблица 1 — Проверка основных игровых сценариев')
table(amelia,5,'Таблица 2 — Проверка пользовательских функций и прогрессии')
table(egor,0,'Таблица 3 — Выявленные проблемы художественного оформления и принятые решения')

# 10 Contributions
h('10. Индивидуальный вклад участников')
h('10.1. Гонин Иван — игровая логика и архитектура',2)
para('Основная зона ответственности Ивана — техническое ядро проекта и его последующая архитектурная переработка. Вклад включает игровой цикл с фиксированным шагом физики, физическую модель Player, прыжок и приседание, двустороннюю гравитацию, препятствия и гравитационные узлы, генерацию объектов, поведение противников, снаряды, обработку попаданий и урона, динамику сложности и интеграцию подсистем.')
para('На завершающем этапе Иван выделил GameController, UIController, WorldSpawner, CollisionSystem и CombatSystem, централизовал состояние через ApplicationState, разделил Screen и GamePhase, уточнил контракты классов, ограничил прямой доступ к изменяемым данным и удалил избыточную абстракцию RenderSystem/Renderable. Отдельной частью работы стали ревью изменений участников и согласование общей архитектуры.')
h('10.2. Вольф Амелия — интерфейс и прогрессия',2)
para('Основная зона ответственности Амелии — пользовательский слой игры. В Hud.pde реализовано отображение здоровья, дистанции, очков, числа уничтоженных противников, комбо, скорости, подсказок и таймеров временных усилений. В UI.pde находятся функции отрисовки экранов и кнопок; UIController.pde обрабатывает переходы, паузу, выбор режима, действия магазина, настройки и сюжетные решения.')
para('Амелия реализовала экран настроек, ползунки яркости, громкости и FPS, пресеты размера окна, логическое масштабирование сцены и преобразование координат мыши. Также в её зоне ответственности — интерфейс сюжетных диалогов и ожидания старта, отображение бонусов, магазин, достижения и подключение экранов к GameSettings и Progression.')
table(amelia,3,'Таблица 4 — Компоненты пользовательского слоя')
h('10.3. Герасев Егор — сценарий, графика, анимация и звук',2)
para('Основная зона ответственности Егора — художественная и творческая составляющая. Он участвовал в разработке мира станции «Аэгис-9», образа безымянного инженера и ИИ АДА, мотивации героя, конфликта и сюжетных реплик. Подбирал и подготавливал графические ресурсы персонажа, дронов, окружения, препятствий и эффектов, организовывал спрайтовые листы и анимационные последовательности.')
para('Егор также отвечал за интеграцию музыкального сопровождения и звуковых эффектов, связанных с движением, попаданиями и взрывами, а также за художественное тестирование. По результатам проверки предлагал изменения, повышающие читаемость сцены: снижение визуальной конкуренции фона с игровыми объектами, контроль минимальной яркости, длительности и контраста эффектов.')
for s in ['разработка визуальной концепции станции «Аэгис-9» и художественного образа персонажей;','подбор и подготовка графики персонажа, дронов, окружения, препятствий и эффектов;','настройка анимационных наборов и согласование кадров с состояниями игровых объектов;','подбор и интеграция музыки и звуков шагов, попаданий и взрывов;','разработка сюжетной основы, лора, образа ИИ АДА и реплик;','художественное тестирование и корректировка контраста, яркости и визуальной нагрузки.']:
    bullet(s)

# Conclusion
h('Заключение')
para('В ходе разработки Gravity Shooter была создана интегрированная игра в среде Processing (Java Mode), объединяющая непрерывное движение игрового мира, физику персонажа, двустороннюю гравитацию, препятствия, противников, стрельбу, сюжетное прохождение и бесконечный режим.')
para('Техническим результатом стала структура, в которой главный скетч отвечает за жизненный цикл приложения, GameController координирует забег, UIController обрабатывает действия интерфейса, World владеет игровыми объектами и делегирует специализированные задачи системам генерации, столкновений и боя. Состояния экранов и фазы забега разделены, а постоянные настройки и прогресс сохраняются отдельными singleton-компонентами.')
para('Пользовательский слой обеспечивает навигацию, HUD, настройку отображения и звука, масштабирование сцены, магазин, достижения и сюжетную подачу. Художественная часть связывает механику с миром орбитальной станции «Аэгис-9» через сценарий, графические ресурсы, анимации, музыку и звуковые эффекты.')
para('Командная разработка позволила распределить независимые направления и затем согласовать их на уровне общих контрактов. Проверка проводилась вручную в игровых сценариях; автоматизированный набор модульных тестов в текущей версии отсутствует. Дальнейшее развитие может включать автоматизацию проверок, дополнительную балансировку и расширение игрового контента.')

# Sources
hs=h('Список источников'); hs.paragraph_format.page_break_before=True
for s in ['Processing Foundation. Processing Reference. URL: https://processing.org/reference/','Processing Foundation. Processing 4. URL: https://processing.org/','Minim. Documentation. URL: https://code.compartmental.net/tools/minim/','Gravity Shooter. Репозиторий исходного кода, ветка MeYuugao. URL: https://github.com/meyuugao/GravityShooter','Brackeys VFX Bundle. URL: https://brackeysgames.itch.io/brackeys-vfx-bundle','Hooded Protagonist (Penzilla). URL: https://penzilla.itch.io/hooded-protagonist','Free Drones Pack (Pixel Art). URL: https://free-game-assets.itch.io/free-drones-pack-pixel-art','Retro Hit SFX. URL: https://samplefocus.com/samples/retro-hit-sfx','Sci-Fi Icon Starter Pack. URL: https://pixartsstore.itch.io/sci-fi-icon-starter-pack-free','DOS-88 Music Library. URL: https://dos88.itch.io/dos-88-music-library','Документы преподавателя с требованиями к оформлению и защите проекта.']:
    bullet(s)

# Appendices
ha=h('Приложения'); ha.paragraph_format.page_break_before=True
h('Приложение А. Состояния интерфейса',2); table(amelia,0)
h('Приложение Б. Показатели HUD',2); table(amelia,1)
h('Приложение В. Слои пользовательской и игровой логики',2); table(amelia,4)
h('Приложение Г. Схема архитектуры',2)
para('Общая схема компонентов вынесена в отдельный файл GravityShooter_Overview.svg в каталоге documentation репозитория. В ней показаны главный скетч, управляющие компоненты, состояние приложения, игровые подсистемы, коллекции мира и общие сервисы. Схема отражает логические обязанности компонентов Processing-скетча, а не набор отдельных Java-модулей.')

doc.core_properties.title='Gravity Shooter — командный отчёт'
doc.core_properties.subject='Итоговый экзаменационный проект по прикладному программированию'
doc.core_properties.author='Гонин Иван, Вольф Амелия, Герасев Егор'
doc.core_properties.keywords='Gravity Shooter, Processing, Java Mode, командный проект'
# Enforce font policy.
for p in doc.paragraphs:
    if p.style.name not in ('Heading 1','Heading 2'):
        for r in p.runs:
            r.font.name='Times New Roman'; r._element.get_or_add_rPr().rFonts.set(qn('w:eastAsia'),'Times New Roman')
            if r.font.size is None: r.font.size=Pt(12)
            r.bold=False; r.italic=False
    else:
        size=16 if p.style.name=='Heading 1' else 14
        for r in p.runs: font(r,size,True)
for t in doc.tables:
    for row in t.rows:
        for cell in row.cells:
            for p in cell.paragraphs:
                p.paragraph_format.first_line_indent=Cm(0)
                for r in p.runs: font(r,10.5)
doc.save(OUT)
print('created',OUT,'paras',len(doc.paragraphs),'tables',len(doc.tables),'images',len(doc.inline_shapes))
