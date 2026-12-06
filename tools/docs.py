#!/usr/bin/env python3
"""Generates the parts of the documentation that must not drift from the watch face:

    docs/settings.md, docs/settings.ru.md, docs/settings.uk.md   every option, from tools/options.json
    docs/img/*.png                                               pictures cut from simulator screenshots
    docs/img/anatomy.png, docs/img/hero.png, store/*.png         composed from those pictures

usage: tools/docs.py [SHOTS_DIR]

Without SHOTS_DIR only the settings reference is written. SHOTS_DIR is the output of
    tools/check.py SHOTS_DIR --devices 47 --only 'doc-*'
"""
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMG = os.path.join(ROOT, 'docs', 'img')
STORE = os.path.join(ROOT, 'store')
SIZE = 416                                         # the 47 mm screen; screenshots carry a 12 px margin
FONT = os.path.expanduser('~/.Garmin/ConnectIQ/Fonts/RobotoCondensed-Bold.ttf')
FONT_TEXT = os.path.expanduser('~/.Garmin/ConnectIQ/Fonts/RobotoCondensed-Regular.ttf')

LANGS = [('', 0), ('.ru', 1), ('.uk', 2)]          # file suffix, index into a text triple
T = {
    'title': ['Settings reference', 'Справочник настроек', 'Довідник налаштувань'],
    'intro': [
        'Every setting of Doba, in the order the Connect IQ app and the on-watch menu show them. '
        'The default value is in **bold**. This page is generated from `tools/options.json`, '
        'the same table the watch face is built from.',
        'Все настройки Doba в том порядке, в каком их показывают приложение Connect IQ и меню на часах. '
        'Значение по умолчанию выделено **жирным**. Страница генерируется из `tools/options.json` — '
        'той же таблицы, из которой собирается циферблат.',
        'Усі налаштування Doba в тому порядку, в якому їх показують застосунок Connect IQ і меню на годиннику. '
        'Значення за замовчуванням виділено **жирним**. Сторінка генерується з `tools/options.json` — '
        'тієї самої таблиці, з якої збирається циферблат.'],
    'option': ['Setting', 'Настройка', 'Налаштування'],
    'values': ['Values', 'Значения', 'Значення'],
    'on': ['on', 'вкл', 'увімк'],
    'off': ['off', 'выкл', 'вимк'],
    'text': ['text typed on the phone (not in the on-watch menu); default', 'текст, вводится в телефоне (в меню часов нет); по умолчанию',
             'текст, вводиться в телефоні (у меню годинника немає); за замовчуванням'],
    'any_field': ['any [data field](#data-fields); default', 'любой [показатель](#data-fields); по умолчанию',
                  'будь-який [показник](#data-fields); за замовчуванням'],
    'any_chart': ['any [chart metric](#chart-metrics); default', 'любая [метрика графика](#chart-metrics); по умолчанию',
                  'будь-яка [метрика графіка](#chart-metrics); за замовчуванням'],
    'utc': ['UTC−12 … UTC+14, whole hours; default', 'UTC−12 … UTC+14, целые часы; по умолчанию',
            'UTC−12 … UTC+14, цілі години; за замовчуванням'],
    'fields': ['Data fields', 'Показатели для полей', 'Показники для полів'],
    'fields_intro': ['What a slot can show, in menu order.', 'Что может показывать слот, в порядке меню.',
                     'Що може показувати слот, у порядку меню.'],
    'charts': ['Chart metrics', 'Метрики графиков', 'Метрики графіків'],
    'charts_intro': ['What a favourite chart can show.', 'Что может показывать избранный график.',
                     'Що може показувати обраний графік.'],
    'presets': ['Presets', 'Наборы', 'Набори'],
    'presets_intro': [
        'Picking a preset sets the options below and leaves everything else (theme, always-on, behaviour) as it is.',
        'Выбор набора задаёт перечисленные ниже настройки, остальное (тема, always-on, поведение) не трогает.',
        'Вибір набору задає перелічені нижче налаштування, решту (тема, always-on, поведінка) не чіпає.'],
    'all_defaults': ['every setting back to its default', 'все настройки возвращаются к значениям по умолчанию',
                     'усі налаштування повертаються до значень за замовчуванням'],
    'back': ['[← Back to the guide](../README.md)', '[← Назад к руководству](../README.ru.md)',
             '[← Назад до посібника](../README.uk.md)'],
}


def magick(*args):
    subprocess.run(['magick', *[str(a) for a in args]], check=True)


# ----------------------------------------------------------------------------- settings reference

def settings_reference(spec, lang):
    def tr(key):
        return T[key][lang]

    by_key = {o['key']: o for g in spec['groups'] for o in g['options']}

    def value_text(opt, value):
        if opt.get('type') == 'bool':
            return tr('on') if value else tr('off')
        if isinstance(opt['values'], str):
            return spec['lists'][opt['values']][value][lang]
        return opt['values'][value][lang]

    out = [f"# {tr('title')}", '', tr('back'), '', tr('intro'), '']
    for group in spec['groups']:
        out += [f"## {group['title'][lang]}", '', f"| {tr('option')} | {tr('values')} |", '|---|---|']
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
                values = ' · '.join(f'**{opt["values"][i][lang]}**' if i == opt['default'] else opt['values'][i][lang]
                                    for i in order)
            out.append(f"| {opt['title'][lang]} | {values} |")
        out.append('')

    out += ['<a name="data-fields"></a>', f"## {tr('fields')}", '', tr('fields_intro'), '']
    out += [f'{n}. {spec["lists"]["fields"][i][lang]}' for n, i in enumerate(spec['orders']['fields'], 1)]
    out += ['', '<a name="chart-metrics"></a>', f"## {tr('charts')}", '', tr('charts_intro'), '']
    out += [f'{n}. {item[lang]}' for n, item in enumerate(spec['lists']['charts'], 1)]

    out += ['', f"## {tr('presets')}", '', tr('presets_intro'), '']
    names = by_key['preset']['values']
    for index, sets in enumerate(spec['presets']):
        if sets is None:
            continue
        if sets == 'defaults':
            out.append(f"- **{names[index][lang]}**: {tr('all_defaults')}.")
            continue
        parts = [f"{by_key[k]['title'][lang]}: {value_text(by_key[k], v)}" for k, v in sets.items() if k in by_key]
        out.append(f"- **{names[index][lang]}**: " + '; '.join(parts) + '.')
    return '\n'.join(out) + '\n'


# ----------------------------------------------------------------------------- pictures

def face(shots, name, out):
    """The round screen of a screenshot, everything outside it transparent."""
    c = SIZE / 2 - 0.5
    magick(os.path.join(shots, f'doc-{name}-47.png'), '-crop', f'{SIZE}x{SIZE}+12+12', '+repage', '-alpha', 'set',
           '(', '-size', f'{SIZE}x{SIZE}', 'xc:none', '-fill', 'white', '-draw', f'circle {c},{c} {c},1', ')',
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
    marks = [(1, 0.745, 0.076, 'r'), (2, 0.335, 0.135, 'l'), (3, 0.235, 0.225, 'l'), (4, 0.80, 0.225, 'r'),
             (5, 0.085, 0.415, 'l'), (6, 0.935, 0.335, 'r'), (7, 0.81, 0.47, 'r'), (8, 0.16, 0.645, 'l'),
             (9, 0.80, 0.785, 'r'), (10, 0.385, 0.885, 'l'), (11, 0.745, 0.924, 'r')]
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


def hero(out):
    """1440x720 banner: three faces and the name."""
    magick('-size', '1440x720', 'xc:#0e0e10',
           *watch('two-charts', 330), '-gravity', 'west', '-geometry', '+70+40', '-compose', 'over', '-composite',
           *watch('night', 330), '-gravity', 'east', '-geometry', '+70+40', '-compose', 'over', '-composite',
           *watch('default', 440), '-gravity', 'center', '-geometry', '+0+40', '-compose', 'over', '-composite',
           '-gravity', 'north', '-stroke', 'none', '-font', FONT, '-fill', '#f2f2f2', '-pointsize', '64',
           '-kerning', '6', '-annotate', '+0+26', 'DOBA', '-kerning', '0',
           '-font', FONT_TEXT, '-fill', '#a8a8ad', '-pointsize', '27', '-annotate', '+0+102',
           'Data-dense, deeply configurable watch face for Garmin Epix Pro (Gen 2)',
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
    for suffix, lang in LANGS:
        with open(os.path.join(ROOT, 'docs', f'settings{suffix}.md'), 'w', encoding='utf-8') as f:
            f.write(settings_reference(spec, lang))
    print('settings reference: 3 languages')
    if len(sys.argv) < 2:
        return

    shots = sys.argv[1]
    names = sorted(f[4:-7] for f in os.listdir(shots) if f.startswith('doc-') and f.endswith('-47.png'))
    for name in names:
        face(shots, name, os.path.join(IMG, f'{name}.png'))
    anatomy(os.path.join(IMG, 'anatomy.png'))
    hero(os.path.join(IMG, 'hero.png'))
    os.makedirs(STORE, exist_ok=True)
    hero(os.path.join(STORE, 'hero-1440x720.png'))
    cover(os.path.join(STORE, 'cover-500.png'))
    for i, name in enumerate(['default', 'two-charts', 'big-chart', 'three-rows', 'night'], 1):
        store_shot(name, os.path.join(STORE, f'screen-{i}-{name}.png'))
    print(f'{len(names)} pictures, anatomy, hero, store images')


if __name__ == '__main__':
    main()
