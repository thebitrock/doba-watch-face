#!/usr/bin/env python3
"""Draws the bitmap fonts for the watches without scalable fonts: Venu 2 and 3, vivoactive 5,
Forerunner 255, the Instinct AMOLED and others. They use the fonts in fonts/<screen width>/,
which the jungle files add to their resources. Run it after changing a size; the output is
committed. Needs Pillow and the SDK's Roboto Condensed (Apache 2.0).

Sizes are shares of the screen width and font heights, as Graphics.getVectorFont takes them, so
that DobaView lays both kinds of font out alike (SIZE_* there; TIME is its ladder of sizes)."""
import json
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.expanduser('~/.Garmin/ConnectIQ/Fonts')
WIDTHS = [218, 240, 260, 320, 360, 390, 416, 454]
# The watches before API 4 keep fonts in their app memory (no graphics pool). Those with 96-132 KB
# take these: one bit a pixel, and only the characters they draw. fonts/<width>-lite/.
LITE = [218, 240, 260, 280]
ASCII = ''.join(map(chr, range(32, 127))) + '°–'
# the date and the units can come in the watch's language: Latin, Greek, Cyrillic
FULL = ASCII + ''.join(map(chr, [*range(0xA1, 0x180), *range(0x386, 0x3CF), *range(0x400, 0x460),
                                 0x490, 0x491, 0x2014, 0x2019, 0x2022, 0x2026, 0x2116]))
# lite: the field values are numbers. The tiny font draws Latin and the units in the three
# languages; the text font also the date, which comes in capitals (À-Þ, Cyrillic).
NUMBERS = '0123456789 .,:-–/°%+'
with open(os.path.join(ROOT, 'tools', 'options.json'), encoding='utf-8') as f:
    UNIT_LETTERS = {ch for key, texts in json.load(f)['strings'].items() if key.startswith('U_')
                    for text in texts for ch in text}
SHORT_TINY = ''.join(sorted(set(ASCII) | UNIT_LETTERS))
SHORT_TEXT = ''.join(sorted(set(SHORT_TINY) | set(map(chr, [*range(0xC0, 0xDF), *range(0x400, 0x430), 0x490]))))
# id in Rez.Fonts: (weight, share of the width, characters)
TEXT = {'Value': ('Bold', 0.08, ASCII), 'Compact': ('Bold', 0.068, ASCII), 'Large': ('Bold', 0.094, ASCII),
        'Text': ('Regular', 0.062, FULL), 'Tiny': ('Regular', 0.052, FULL)}
# the heights the time can be drawn at, largest first (BitmapFonts.TIME in source/Fonts.mc)
TIME = [0.47, 0.43, 0.39, 0.36, 0.33, 0.31, 0.28, 0.25, 0.22]


def draw(path, weight, height, chars, advance_of, mono, apart=''):
    """A BMFont pair: lineHeight = the font's ascent and descent = height, as a vector font's.
    advance_of rounds the advances; mono draws without antialiasing, hinted to whole pixels.
    The characters of apart begin one pixel in and are never narrower than their ink.
    Returns the advance of each character."""
    ttf = os.path.join(FONTS, f'RobotoCondensed-{weight}.ttf')
    asc, desc = ImageFont.truetype(ttf, 1000).getmetrics()
    font = ImageFont.truetype(ttf, height * 1000 / (asc + desc))
    base = round(height * asc / (asc + desc))
    side = max(128, int(height * len(chars) ** 0.5))         # a roughly square sheet
    glyphs, x, y, row = [], 0, 0, 0
    for ch in chars:
        left, top, right, bottom = font.getbbox(ch, anchor='ls')
        w, h = max(right - left, 0), max(bottom - top, 0)
        if x + w + 1 > side:
            x, y, row = 0, y + row + 1, 0
        glyphs.append((ch, x, y, w, h, left, base + top, advance_of(font.getlength(ch))))
        x, row = x + w + 1, max(row, h)
    sheet = Image.new('L', (side, y + row + 1), 0)
    pen = ImageDraw.Draw(sheet)
    if mono:
        pen.fontmode = '1'
    for ch, gx, gy, w, h, left, yoff, _ in glyphs:
        if w and h:
            pen.text((gx - left, gy - (yoff - base)), ch, font=font, fill=255, anchor='ls')
    sheet.save(path + '.png', optimize=True)
    name = os.path.basename(path)
    with open(path + '.fnt', 'w', encoding='utf-8') as f:
        f.write(f'info face="Roboto Condensed {weight}" size={height} unicode=1 aa=1 padding=0,0,0,0 spacing=1,1\n'
                f'common lineHeight={height} base={base} scaleW={side} scaleH={sheet.height} pages=1 packed=0\n'
                f'page id=0 file="{name}.png"\n'
                f'chars count={len(glyphs)}\n')
        for ch, gx, gy, w, h, left, yoff, advance in glyphs:
            if ch in apart:
                ink = sheet.crop((gx, gy, gx + w, gy + h)).getbbox()
                left = 1 - ink[0]
                advance = max(advance, left + ink[2])
            f.write(f'char id={ord(ch)} x={gx} y={gy} width={w} height={h} xoffset={left} yoffset={yoff} '
                    f'xadvance={advance} page=0 chnl=15\n')
    return {ch: advance for ch, _, _, _, _, _, _, advance in glyphs}


def main():
    for width, lite in [(w, False) for w in WIDTHS] + [(w, True) for w in LITE]:
        out = os.path.join(ROOT, 'fonts', f'{width}-lite' if lite else str(width))
        os.makedirs(out, exist_ok=True)
        # heights as DobaView asks a vector font for them: the data ones cut off, the time's rounded
        fonts = [(name, weight, int(width * share), chars) for name, (weight, share, chars) in TEXT.items()]
        fonts += [(f'Time{i}', 'Bold', round(width * share), '0123456789:') for i, share in enumerate(TIME)]
        xml, widths = [], []
        for name, weight, height, chars in fonts:
            file = name.lower()
            # The values' advances round down: to the nearest, a row of them came out wider than in
            # the vector font and too near the thick arcs. At 240 px that made the digits of
            # Compact touch: their 6.89 px became 6, all of it ink.
            # Small text on the MIP watches (218 and 260 px) goes without antialiasing: its thin strokes
            # would fade into the black (the middle leg of an «m» did).
            mono = lite or (width <= 260 and name in ('Text', 'Tiny'))
            if lite and chars != '0123456789:':
                chars = {'Text': SHORT_TEXT, 'Tiny': SHORT_TINY}.get(name, NUMBERS)
            advances = draw(os.path.join(out, file), weight, height, chars,
                            int if name in ('Value', 'Compact', 'Large') else round, mono,
                            '0123456789' if (width, name) == (240, 'Compact') else '')
            if name.startswith('Time'):
                widths.append(sum(advances[ch] for ch in '00:00'))
            smooth = 'false' if lite else 'true'
            xml.append(f'        <font id="{name}" filename="{file}.fnt" antialias="{smooth}"/>')
        with open(os.path.join(out, 'fonts.xml'), 'w') as f:
            # the width of "00:00" at each time size: the layout picks one without loading them all
            f.write('<resources>\n    <fonts>\n' + '\n'.join(xml) + '\n    </fonts>\n'
                    f'    <jsonData id="TimeWidths">{widths}</jsonData>\n</resources>\n')
        print(os.path.basename(out), 'fonts', len(fonts))


if __name__ == '__main__':
    main()
