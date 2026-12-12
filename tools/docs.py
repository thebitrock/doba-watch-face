#!/usr/bin/env python3
"""Generates the parts of the documentation that must not drift from the watch face:

    docs/settings.md, docs/settings.ru.md, docs/settings.uk.md   the settings guide, from tools/options.json
    docs/img/*.png                                               pictures cut from simulator screenshots
    docs/img/anatomy.png, docs/img/hero.png, store/*.png         composed from those pictures

usage: tools/docs.py [SHOTS_DIR]

Without SHOTS_DIR only the settings guide is written (it shows the pictures that exist). SHOTS_DIR is the output of
    tools/check.py SHOTS_DIR --devices 47 --only 'doc-*'
"""
import json
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMG = os.path.join(ROOT, 'docs', 'img')
STORE = os.path.join(ROOT, 'store')
SIZE = 416                                         # the 47 mm screen; screenshots carry a 12 px margin
FONT = os.path.expanduser('~/.Garmin/ConnectIQ/Fonts/RobotoCondensed-Bold.ttf')
FONT_TEXT = os.path.expanduser('~/.Garmin/ConnectIQ/Fonts/RobotoCondensed-Regular.ttf')

LANGS = [('', 0), ('.ru', 1), ('.uk', 2)]          # file suffix, index into a text triple
MENU_LANG = ['eng', 'rus', 'ukr']                  # the language of the on-watch menu pictures
T = {
    'title': ['Settings guide', 'Руководство по настройкам', 'Посібник із налаштувань'],
    'back': ['[← Back to the main page](../README.md)', '[← Назад на главную](../README.ru.md)',
             '[← Назад на головну](../README.uk.md)'],
    'intro': [
        'Every setting of Doba, in the order the Connect IQ app and the on-watch menu show them: what it does, '
        'its values and the default (in **bold**). The explanations are the same ones the Connect IQ app shows '
        'when you pick a value from a list. This page is generated from `tools/options.json`, the table the watch face is built from.',
        'Все настройки Doba в том порядке, в каком их показывают приложение Connect IQ и меню на часах: что делает '
        'каждая, её значения и значение по умолчанию (**жирным**). Пояснения те же, что показывает Connect IQ при '
        'выборе значения. Страница генерируется из `tools/options.json` — таблицы, из которой собирается циферблат.',
        'Усі налаштування Doba в тому порядку, в якому їх показують застосунок Connect IQ і меню на годиннику: що '
        'робить кожне, його значення та значення за замовчуванням (**жирним**). Пояснення ті самі, що показує '
        'Connect IQ під час вибору значення. Сторінка генерується з `tools/options.json` — таблиці, з якої збирається циферблат.'],
    'pictures': [
        'The pictures of the watch face come from the Connect IQ simulator (Epix Pro 47 mm) with sample data.',
        'Снимки циферблата сделаны в симуляторе Connect IQ (Epix Pro 47 мм) с демонстрационными данными; язык часов на них английский, поэтому дата и единицы написаны по-английски.',
        'Знімки циферблата зроблено в симуляторі Connect IQ (Epix Pro 47 мм) з демонстраційними даними; мова годинника на них англійська, тому дата й одиниці написані англійською.'],
    'where': ['Where the settings are', 'Где находятся настройки', 'Де розташовані налаштування'],
    'phone': ['On the phone', 'В телефоне', 'У телефоні'],
    'phone_steps': [
        ['Open the **Connect IQ** app (the watch must be connected).',
         'Tap your watch at the top, then **My Watch Faces**.',
         'Tap **Doba**, then **Settings**.',
         'The settings come as one list, in the order of the groups below. Tap a setting to see its explanation and choose a value.',
         'Tap **Save** (or go back): the watch face changes at once.'],
        ['Откройте приложение **Connect IQ** (часы должны быть подключены).',
         'Нажмите на свои часы вверху, затем **Мои циферблаты**.',
         'Нажмите **Doba**, затем **Настройки**.',
         'Настройки идут одним списком, в порядке групп ниже. Нажмите на настройку, чтобы увидеть пояснение и выбрать значение.',
         'Нажмите **Сохранить** (или вернитесь назад): циферблат изменится сразу.'],
        ['Відкрийте застосунок **Connect IQ** (годинник має бути під\'єднаний).',
         'Натисніть на свій годинник угорі, потім **Мої циферблати**.',
         'Натисніть **Doba**, потім **Налаштування**.',
         'Налаштування йдуть одним списком, у порядку груп нижче. Натисніть на налаштування, щоб побачити пояснення й вибрати значення.',
         'Натисніть **Зберегти** (або поверніться назад): циферблат зміниться одразу.']],
    'phone_note': [
        'The phone settings work for a copy installed from the Connect IQ Store. A copy installed by cable is set up from the watch.',
        'Настройки в телефоне работают для копии, установленной из магазина Connect IQ. Копия, установленная по кабелю, настраивается с часов.',
        'Налаштування в телефоні працюють для копії, встановленої з магазину Connect IQ. Копія, встановлена кабелем, налаштовується з годинника.'],
    'watch': ['On the watch', 'На часах', 'На годиннику'],
    'watch_steps': [
        ['Hold **MENU** (the middle button on the left) and choose **Watch Face**.',
         'Scroll to **Doba** and choose **Customize**.',
         'Pick a group, then a setting, then a value. Every choice is saved at once.',
         'Press **BACK** until you are on the watch face again.'],
        ['Удерживайте **MENU** (средняя кнопка слева) и выберите **Циферблат**.',
         'Пролистайте до **Doba** и выберите **Настроить**.',
         'Выберите группу, затем настройку, затем значение. Каждый выбор сохраняется сразу.',
         'Нажимайте **BACK**, пока не вернётесь на циферблат.'],
        ['Утримуйте **MENU** (середня кнопка ліворуч) і виберіть **Циферблат**.',
         'Прогорніть до **Doba** і виберіть **Налаштувати**.',
         'Виберіть групу, потім налаштування, потім значення. Кожен вибір зберігається одразу.',
         'Натискайте **BACK**, доки не повернетеся на циферблат.']],
    'menu_caps': [['Groups', 'A group', 'Values of a setting'], ['Группы', 'Группа', 'Значения настройки'],
                  ['Групи', 'Група', 'Значення налаштування']],
    'watch_note': [
        'The watch menu has everything except the custom theme colour, which has to be typed on the phone.',
        'В меню часов есть всё, кроме своего цвета темы: его нужно ввести в телефоне.',
        'У меню годинника є все, крім свого кольору теми: його треба ввести в телефоні.'],
    'tip': [
        '**New here?** Start with **Quick start → Apply a preset**, look at the result, then change single settings.',
        '**Впервые здесь?** Начните с **Быстрый старт → Применить набор**, посмотрите на результат, затем меняйте отдельные настройки.',
        '**Уперше тут?** Почніть із **Швидкий старт → Застосувати набір**, подивіться на результат, потім змінюйте окремі налаштування.'],
    'contents': ['Groups', 'Группы', 'Групи'],
    'values': ['Values', 'Значения', 'Значення'],
    'on': ['on', 'вкл', 'увімк'],
    'off': ['off', 'выкл', 'вимк'],
    'text': ['text typed on the phone; default', 'текст, вводится в телефоне; по умолчанию',
             'текст, вводиться в телефоні; за замовчуванням'],
    'any_field': ['any of the [data fields](#data-fields); default', 'любой из [показателей](#data-fields); по умолчанию',
                  'будь-який із [показників](#data-fields); за замовчуванням'],
    'any_chart': ['any of the [chart metrics](#chart-metrics); default', 'любая из [метрик графиков](#chart-metrics); по умолчанию',
                  'будь-яка з [метрик графіків](#chart-metrics); за замовчуванням'],
    'utc': ['UTC−12 … UTC+14, whole hours; default', 'UTC−12 … UTC+14, целые часы; по умолчанию',
            'UTC−12 … UTC+14, цілі години; за замовчуванням'],
    'fields': ['Data fields', 'Показатели для полей', 'Показники для полів'],
    'fields_intro': ['What a field can show, in menu order.', 'Что может показывать поле, в порядке меню.',
                     'Що може показувати поле, у порядку меню.'],
    'charts': ['Chart metrics', 'Метрики графиков', 'Метрики графіків'],
    'charts_intro': ['What a favourite chart can show.', 'Что может показывать избранный график.',
                     'Що може показувати обраний графік.'],
    'presets': ['What each preset sets', 'Что задаёт каждый набор', 'Що задає кожен набір'],
    'presets_intro': [
        'A preset sets the options below and leaves everything else (theme, always-on, behaviour) as it is.',
        'Набор задаёт перечисленные ниже настройки, остальное (тема, always-on, поведение) не трогает.',
        'Набір задає перелічені нижче налаштування, решту (тема, always-on, поведінка) не чіпає.'],
    'all_defaults': ['every setting back to its default', 'все настройки возвращаются к значениям по умолчанию',
                     'усі налаштування повертаються до значень за замовчуванням'],
}

# The pictures shown under each group: (picture, caption). A caption is a text triple, or
# ('layout', n) / ('preset', n) / ('aod', n) to take the name of that value from the options.
PICTURES = {
    'presets': [('full', ('preset', 1)), ('preset-health', ('preset', 2)), ('preset-active', ('preset', 3)),
                ('preset-minimal', ('preset', 4))],
    'look': [('full', ('layout', 0)), ('large', ('layout', 1)), ('minimal', ('layout', 2)),
             ('two-charts', ('layout', 3)), ('big-chart', ('layout', 4)), ('three-rows', ('layout', 5)),
             ('rows-chart', ('layout', 6)), ('pair-rows', ('layout', 7)), ('default', ('layout', 8))],
    'time': [('look-custom', ['Roboto Condensed Bold, white minutes, date «SUN 06.12»',
                              'Roboto Condensed Bold, белые минуты, дата «SUN 06.12»',
                              'Roboto Condensed Bold, білі хвилини, дата «SUN 06.12»']),
             ('look-purple', ['Swiss 721 Bold, dimmed minutes, no leading zero, date «06.12»',
                              'Swiss 721 Bold, приглушённые минуты, без ведущего нуля, дата «06.12»',
                              'Swiss 721 Bold, приглушені хвилини, без нуля на початку, дата «06.12»']),
             ('look-mint', ['Roboto Condensed, larger time, grey minutes, date with the week number',
                            'Roboto Condensed, крупное время, серые минуты, дата с номером недели',
                            'Roboto Condensed, більший час, сірі хвилини, дата з номером тижня']),
             ('look-classic', ['Swiss 721', 'Swiss 721', 'Swiss 721']),
             ('look-round', ['Noto Sans', 'Noto Sans', 'Noto Sans']),
             ('look-slab', ['Pridi', 'Pridi', 'Pridi']),
             ('look-serif', ['Sakkal Majalla Bold', 'Sakkal Majalla Bold', 'Sakkal Majalla Bold'])],
    'slots': [('three-rows', ['Nine fields: fields 1–3 in row 1, 4–6 in row 2, 7–9 in row 3',
                              'Девять полей: 1–3 в первом ряду, 4–6 во втором, 7–9 в третьем',
                              'Дев\'ять полів: 1–3 у першому ряду, 4–6 у другому, 7–9 у третьому']),
              ('fields', ['Weather, sun, moon, second time zone, climb, week number',
                          'Погода, солнце, Луна, второй часовой пояс, набор высоты, номер недели',
                          'Погода, сонце, Місяць, другий часовий пояс, набір висоти, номер тижня']),
              ('state', ['Values coloured by state', 'Цвет значения по состоянию', 'Колір значення за станом'])],
    'arcs': [('straight', ['Rows by the arcs: straight', 'Строки у дуг: прямые', 'Рядки біля дуг: прямі']),
             ('look-custom', ['Segmented arcs; top arc: stress, bottom arc: Body Battery',
                              'Сегментные дуги; верхняя: стресс, нижняя: Body Battery',
                              'Сегментні дуги; верхня: стрес, нижня: Body Battery']),
             ('look-purple', ['Thick arcs', 'Толстые дуги', 'Товсті дуги']),
             ('look-mint', ['Thin segmented arcs', 'Тонкие сегментные дуги', 'Тонкі сегментні дуги'])],
    'charts': [('zones', ['Stress as a line, coloured by zone, current value',
                          'Стресс линией, цвет по зонам, текущее значение',
                          'Стрес лінією, колір за зонами, поточне значення']),
               ('daily', ['Steps and distance per day; grey days missed the goal',
                          'Шаги и дистанция по дням; серые дни — цель не достигнута',
                          'Кроки й дистанція по днях; сірі дні — ціль не досягнуто']),
               ('forecast', ['Weather forecast: temperature line, chance of rain bars',
                             'Прогноз погоды: температура линией, осадки столбцами',
                             'Прогноз погоди: температура лінією, опади стовпцями']),
               ('big-chart', ['Heart rate as a filled line, coloured by zone',
                              'Пульс линией с заливкой, цвет по зонам',
                              'Пульс лінією із заливкою, колір за зонами'])],
    'aod': [('aod-time', ('aod', 0)), ('aod-fields', ('aod', 1)), ('aod-full', ('aod', 3)),
            ('aod-full-two-charts', ['The whole face in the «Two charts» layout', 'Весь циферблат в раскладке «Два графика»',
                                     'Увесь циферблат у розкладці «Два графіки»'])],
    'status': [('status', ['Phone disconnected, Do Not Disturb, alarm', 'Телефон отключён, «Не беспокоить», будильник',
                           'Телефон від\'єднано, «Не турбувати», будильник'])],
    'behave': [('night', ['Night mode (red screen)', 'Ночной режим (красный экран)', 'Нічний режим (червоний екран)']),
               ('saver', ['Battery saver: no seconds, a low battery icon', 'Экономия заряда: без секунд, значок низкого заряда',
                          'Економія заряду: без секунд, значок низького заряду'])],
}


def magick(*args):
    subprocess.run(['magick', *[str(a) for a in args]], check=True)


# ----------------------------------------------------------------------------- settings guide

def picture_row(items, width=200):
    """An HTML table row of pictures with captions; pictures that do not exist yet are left out."""
    cells = [f'<td align="center" valign="top" width="{width + 20}"><img src="img/{name}.png" width="{width}" alt=""><br>{caption}</td>'
             for name, caption in items if os.path.exists(os.path.join(IMG, f'{name}.png'))]
    rows = ['<tr>\n' + '\n'.join(cells[i:i + 4]) + '\n</tr>' for i in range(0, len(cells), 4)]
    return ['<table>', *rows, '</table>', ''] if cells else []


def settings_guide(spec, lang):
    def tr(key):
        return T[key][lang]

    by_key = {o['key']: o for g in spec['groups'] for o in g['options']}

    def name(texts):
        """A name as the reader meets it. The Connect IQ phone app shows English on a phone set
        to Ukrainian (Garmin's store has no Ukrainian), so that guide gives both names."""
        return f'{texts[lang]} ({texts[0]})' if lang == 2 else texts[lang]

    def value_text(opt, value):
        if opt.get('type') == 'bool':
            return tr('on') if value else tr('off')
        if isinstance(opt['values'], str):
            return spec['lists'][opt['values']][value][lang]
        return opt['values'][value][lang]

    def caption(c):
        if isinstance(c, tuple):
            return by_key[{'layout': 'layout', 'preset': 'preset', 'aod': 'aod'}[c[0]]]['values'][c[1]][lang]
        return c[lang]

    out = [f"# {tr('title')}", '', tr('back'), '', tr('intro'), '', tr('pictures'), '']

    out += [f"## {tr('where')}", '', f"### {tr('phone')}", '']
    out += [f'{n}. {step}' for n, step in enumerate(tr('phone_steps'), 1)]
    out += ['', tr('phone_note'), '']
    if lang == 2:
        out += ['> **Мова в телефоні.** На телефоні з українською мовою застосунок Connect IQ показує ці налаштування '
                'англійською: магазин Garmin поки не підтримує українську '
                '([помилка CIQQA-4192](https://forums.garmin.com/developer/connect-iq/i/bug-reports/ukrainian), Garmin її визнав). '
                'Тому в цьому посібнику поруч з українськими назвами в дужках стоять англійські. '
                'Меню на годиннику українське, якщо мова годинника українська.', '']
    out += [f"### {tr('watch')}", '']
    out += [f'{n}. {step}' for n, step in enumerate(tr('watch_steps'), 1)]
    out += ['']
    out += picture_row([(f'menu-{MENU_LANG[lang]}-{n}', tr('menu_caps')[n - 1]) for n in (1, 2, 3)])
    out += [tr('watch_note'), '', tr('tip'), '', f"### {tr('contents')}", '']
    out += [f"{n}. [{name(g['title'])}](#{g['id']}): {g['about'][lang]}" for n, g in enumerate(spec['groups'], 1)]
    out += ['']

    for n, group in enumerate(spec['groups'], 1):
        out += [f'<a name="{group["id"]}"></a>', f"## {n}. {name(group['title'])}", '', group['about'][lang], '']
        out += picture_row([(name, caption(c)) for name, c in PICTURES.get(group['id'], [])])
        for opt in group['options']:
            if opt.get('type') == 'bool':
                first, second = (tr('on'), tr('off')) if opt['default'] else (tr('off'), tr('on'))
                values = f'**{first}** · {second}'
            elif opt.get('type') == 'text':
                values = f"{tr('text')} **{opt['default']}**"
            elif isinstance(opt['values'], str):
                kind = {'fields': 'any_field', 'charts': 'any_chart', 'utc': 'utc'}[opt['values']]
                values = f"{tr(kind)} **{value_text(opt, opt['default'])}**"
            else:
                order = opt.get('order', range(len(opt['values'])))
                values = ' · '.join(f'**{name(opt["values"][i])}**' if i == opt['default'] else name(opt['values'][i])
                                    for i in order)
            out += [f"#### {name(opt['title'])}", '', opt['hint'][lang], '', f"{tr('values')}: {values}", '']

    out += ['<a name="data-fields"></a>', f"## {tr('fields')}", '', tr('fields_intro'), '']
    out += [f'{n}. {name(spec["lists"]["fields"][i])}' for n, i in enumerate(spec['orders']['fields'], 1)]
    out += ['', '<a name="chart-metrics"></a>', f"## {tr('charts')}", '', tr('charts_intro'), '']
    out += [f'{n}. {name(item)}' for n, item in enumerate(spec['lists']['charts'], 1)]

    out += ['', f"## {tr('presets')}", '', tr('presets_intro'), '']
    names = by_key['preset']['values']
    for index, sets in enumerate(spec['presets']):
        if sets is None:
            continue
        if sets == 'defaults':
            out.append(f"- **{name(names[index])}**: {tr('all_defaults')}.")
            continue
        parts = [f"{by_key[k]['title'][lang]}: {value_text(by_key[k], v)}" for k, v in sets.items() if k in by_key]
        out.append(f"- **{name(names[index])}**: " + '; '.join(parts) + '.')
    return '\n'.join(out) + '\n'


# ----------------------------------------------------------------------------- pictures

def screen_size(dev):
    """Width and height of a watch screen: '47' is the watch of the guide's pictures."""
    if dev == '47':
        return SIZE, SIZE
    path = os.path.expanduser(f'~/.Garmin/ConnectIQ/Devices/{dev}/simulator.json')
    location = json.load(open(path))['display']['location']
    return location['width'], location['height']


def face(shots, name, out, dev='47'):
    """The screen of a screenshot, everything outside it transparent: a circle, or on a rectangular
    screen a rectangle with round corners."""
    w, h = screen_size(dev)
    c = w / 2 - 0.5
    shape = f'circle {c},{c} {c},1' if w == h else f'roundrectangle 0,0 {w - 1},{h - 1} {w * 0.2},{w * 0.2}'
    magick(os.path.join(shots, f'doc-{name}-{dev}.png'), '-crop', f'{w}x{h}+12+12', '+repage', '-alpha', 'set',
           '(', '-size', f'{w}x{h}', 'xc:none', '-fill', 'white', '-draw', shape, ')',
           '-compose', 'DstIn', '-composite', '-strip', out)


def watch(name, diameter):
    """Magick arguments for a face on a dark disc with a thin rim, as one layer of that size."""
    rim = round(diameter * 0.045)
    full = diameter + 2 * rim
    c = full / 2 - 0.5
    return ['(', '-size', f'{full}x{full}', 'xc:none', '-fill', '#17171a', '-stroke', '#34343a', '-strokewidth', '2',
            '-draw', f'circle {c},{c} {c},1.5', '-stroke', 'none',
            '(', os.path.join(IMG, f'{name}.png'), '-resize', f'{diameter}x{diameter}', ')',
            '-gravity', 'center', '-compose', 'over', '-composite', ')']


def anatomy(out):
    """The default face with numbered callouts; the legend is in the READMEs."""
    scale, x0, y0, w, h = 1.5, 238, 48, 1100, 720
    d = SIZE * scale
    # number, point on the face (fractions: the item's edge on the marker's side), side of the marker
    marks = [(1, 0.745, 0.076, 'r'), (2, 0.316, 0.128, 'l'), (3, 0.235, 0.225, 'l'), (4, 0.80, 0.225, 'r'),
             (5, 0.085, 0.415, 'l'), (6, 0.935, 0.335, 'r'), (7, 0.81, 0.47, 'r'), (8, 0.16, 0.645, 'l'),
             (9, 0.80, 0.785, 'r'), (10, 0.342, 0.885, 'l'), (11, 0.745, 0.924, 'r')]
    args = ['-size', f'{w}x{h}', 'xc:#0e0e10', *watch('status', int(d)), '-gravity', 'northwest',
            '-geometry', f'+{x0 - round(d * 0.045)}+{y0 - round(d * 0.045)}', '-compose', 'over', '-composite']
    draw = []
    rows = {'l': 0, 'r': 0}
    for number, fx, fy, side in marks:
        px, py = x0 + fx * d, y0 + fy * d
        mx = 96 if side == 'l' else w - 96
        my = max(py, rows[side] + 52)                       # markers of one side never overlap
        rows[side] = my
        draw += ['-stroke', '#77777d', '-strokewidth', '2', '-fill', 'none', '-draw', f'line {mx},{my} {px},{py}',
                 '-stroke', 'none', '-fill', '#ffc24a', '-draw', f'circle {px},{py} {px + 5},{py}',
                 '-draw', f'circle {mx},{my} {mx + 21},{my}',
                 '-fill', '#0e0e10', '-font', FONT, '-pointsize', '26', '-gravity', 'northwest',
                 '-annotate', f'+{mx - (7 if number < 10 else 13)}+{my - 16}', str(number)]
    magick(*args, *draw, '-strip', out)


# The watches of the banner, the outer ones first: each tucks under its inner neighbour.
# (screenshot case, watch, width of the screen on the banner, offset from the middle)
HERO = [('big-chart', 'fr255s', 180, -590), ('night', 'fenix7', 180, 590), ('pair-rows', 'venux1', 270, -365),
        ('rows-chart', 'fenix847mm', 280, 365), ('default', '47', 400, 0)]


def body(screen, width, dev):
    """Magick arguments for a watch around a screen: a plain case and its buttons (our own drawing,
    not Garmin's artwork), as one layer."""
    w, h = screen_size(dev)
    height = round(width * h / w)
    rim, knob = round(width * 0.06), round(width * 0.035)
    full_w, full_h = width + 2 * (rim + knob), height + 2 * (rim + knob)
    cx, cy = full_w / 2 - 0.5, full_h / 2 - 0.5
    buttons = ['-stroke', '#4a4a52', '-strokewidth', str(knob * 2), '-fill', 'none']
    if w == h:
        r = width / 2 + rim
        for start, stop in ((-37, -23), (23, 37), (143, 157), (173, 187), (203, 217)):   # two right, three left
            buttons += ['-draw', f'ellipse {cx},{cy} {r},{r} {start},{stop}']
        case = f'circle {cx},{cy} {cx},{cy - r}'
        glass = f'circle {cx},{cy} {cx},{cy - width / 2 - 2}'
    else:
        right = cx + width / 2 + rim
        for y in (cy - height * 0.2, cy + height * 0.08):
            buttons += ['-draw', f'line {right},{y} {right},{y + height * 0.13}']
        corner = width * 0.2 + rim
        case = (f'roundrectangle {cx - width / 2 - rim},{cy - height / 2 - rim} '
                f'{cx + width / 2 + rim},{cy + height / 2 + rim} {corner},{corner}')
        glass = (f'roundrectangle {cx - width / 2 - 2},{cy - height / 2 - 2} '
                 f'{cx + width / 2 + 2},{cy + height / 2 + 2} {width * 0.2},{width * 0.2}')
    return ['(', '-size', f'{full_w}x{full_h}', 'xc:none', *buttons, '-fill', '#1d1d21', '-stroke', '#4a4a52',
            '-strokewidth', '2', '-draw', case, '-fill', '#000000', '-stroke', '#2c2c33', '-draw', glass,
            '-stroke', 'none', '(', screen, '-resize', f'{width}x{height}', ')',
            '-gravity', 'center', '-compose', 'over', '-composite', ')']


def hero(shots, out):
    """1440x720 banner: five watches, the name and what is inside."""
    with tempfile.TemporaryDirectory() as tmp:
        watches = []
        for case, dev, width, dx in HERO:
            screen = os.path.join(tmp, f'{dev}.png')
            face(shots, case, screen, dev)
            watches += [*body(screen, width, dev), '-gravity', 'center', '-geometry', f'{dx:+d}+30',
                        '-compose', 'over', '-composite']
        magick('-size', '1440x720', 'xc:#0e0e10', *watches,
               '-gravity', 'north', '-stroke', 'none', '-font', FONT, '-fill', '#f2f2f2', '-pointsize', '64',
               '-kerning', '6', '-annotate', '+0+22', 'DOBA', '-kerning', '0',
               '-font', FONT_TEXT, '-fill', '#a8a8ad', '-pointsize', '27', '-annotate', '+0+98',
               'Data-dense, deeply configurable watch face for Garmin AMOLED and MIP watches',
               '-gravity', 'south', '-fill', '#8c8c92', '-pointsize', '23', '-annotate', '+0+22',
               '9 layouts  ·  33 data fields  ·  13 charts  ·  12 themes  ·  always-on  ·  night mode',
               '-strip', out)


def cover(out):
    """500x500 store cover: one face."""
    magick('-size', '500x500', 'xc:#0e0e10', *watch('default', 420), '-gravity', 'center', '-compose', 'over',
           '-composite', '-strip', '-define', 'png:compression-level=9', out)


def store_shot(name, out):
    """A store screen image: the face on black, under 150 KB."""
    magick('-size', f'{SIZE}x{SIZE}', 'xc:black', os.path.join(IMG, f'{name}.png'), '-gravity', 'center',
           '-compose', 'over', '-composite', '-strip', '-define', 'png:compression-level=9', out)


def main():
    spec = json.load(open(os.path.join(ROOT, 'tools', 'options.json'), encoding='utf-8'))
    os.makedirs(IMG, exist_ok=True)
    if len(sys.argv) > 1:
        shots = sys.argv[1]
        names = sorted(f[4:-7] for f in os.listdir(shots) if f.startswith('doc-') and f.endswith('-47.png'))
        for name in names:
            face(shots, name, os.path.join(IMG, f'{name}.png'))
        anatomy(os.path.join(IMG, 'anatomy.png'))
        hero(shots, os.path.join(IMG, 'hero.png'))
        os.makedirs(STORE, exist_ok=True)
        hero(shots, os.path.join(STORE, 'hero-1440x720.png'))
        cover(os.path.join(STORE, 'cover-500.png'))
        for i, name in enumerate(['default', 'rows-chart', 'pair-rows', 'big-chart', 'night'], 1):
            store_shot(name, os.path.join(STORE, f'screen-{i}-{name}.png'))
        print(f'{len(names)} pictures, anatomy, hero, store images')
    for suffix, lang in LANGS:
        with open(os.path.join(ROOT, 'docs', f'settings{suffix}.md'), 'w', encoding='utf-8') as f:
            f.write(settings_guide(spec, lang))
    print('settings guide: 3 languages')


if __name__ == '__main__':
    main()
