#!/usr/bin/env python3
"""Renders the watch face in the Connect IQ simulator for a matrix of option sets and watch
sizes, and measures every frame: how close content comes to the arcs and to the screen edge,
the luminance of always-on frames, and the memory in use.

usage: tools/check.py OUT_DIR [--devices 47,42,51] [--only NAME[,NAME*]] [--compare DIR] [--where] [--jobs N]
       tools/check.py OUT_DIR [--devices 47,42,51] --start KEY=VALUE[,KEY=VALUE] [--jobs N]

--devices takes the Epix sizes (42, 47, 51), the classes in CLASSES (one watch per kind of
screen and set of typefaces, e.g. mip260) or any device id of the SDK that the manifest lists.

The cases are built into one test app per watch size and language, several on the watches with
96 or 112 KB (monkey.demo.jungle, fixed data, see source/Demo.mc), which walks through them by
itself while this script grabs each frame; the pictures are measured in parallel. Two runs of
the same code give identical pictures; --compare DIR counts differing pixels against an earlier
run. --where adds the picture coordinates of the point that is closest to an arc.

--jobs N checks up to N watches at a time, each with a simulator of its own that nobody else sees.
--start runs no cases: it starts the watch build itself (monkey.jungle, live data) with these settings
(the keys and values of tools/options.json) and says whether the face stops.

The simulator runs inside the 'garmin' toolbox (without the toolbox command: directly) on a hidden
display. Without --jobs it stays there after the run; stop it with:
    pkill -x simulator; pkill -x openbox; pkill -x Xvfb
"""
import argparse
import concurrent.futures
import fcntl
import json
import math
import multiprocessing
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CIQ = os.path.expanduser('~/.Garmin/ConnectIQ')
SDK = open(os.path.join(CIQ, 'current-sdk.cfg')).read().strip().rstrip('/')
KEY = os.path.join(CIQ, 'developer_key.der')
TMP = os.path.join(ROOT, 'build', 'check')          # under $HOME, so the toolbox sees it too
# the simulator needs libraries of Ubuntu 22.04; in the toolbox already (--jobs) or without one: directly
BOX = ['toolbox', 'run', '-c', 'garmin'] if shutil.which('toolbox') and not os.path.exists('/run/.toolboxenv') else []
DEVICES = {'42': 'epix2pro42mm', '47': 'epix2pro47mm', '51': 'epix2pro51mm'}
ALL = ['47', '42', '51']
# One watch for each kind of screen and set of typefaces the face supports; the others of a
# class draw the same pictures. 'nobionic': without the stock time typeface.
CLASSES = {'amoled360': 'fr265s', 'amoled390': 'fr170', 'amoled416': 'fenix843mm', 'amoled454': 'fenix847mm',
           'amoled454nobionic': 'fr970', 'amoled466': 'fenix9pro51mm', 'mip240': 'fenix7s', 'mip260': 'fenix7',
           'mip260nobionic': 'fenix8solar47mm', 'mip280': 'fenix7x', 'mip280nobionic': 'enduro3',
           # without scalable Roboto Condensed: the bitmap fonts of source/Fonts.mc
           'bitmap218': 'fr255s', 'bitmap260': 'fr255', 'bitmap360': 'venu2s', 'bitmap390': 'vivoactive5',
           'bitmap416': 'venu2', 'bitmap454': 'venu3',
           'rect320': 'venusq2', 'rect448': 'venux1',   # rectangular screens
           # before API 4: no graphics pool; lite = 112-132 KB, one-bit fonts
           'old218': 'vivoactive4s', 'old240': 'venusqm', 'old260': 'vivoactive4', 'old390': 'venu', 'oldnobb': 'd2air',
           'lite260': 'fenix6pro', 'lite280': 'fenix6xpro', 'lite280tight': 'enduro', 'litenoweather': 'approachs62',
           # 96 KB, no on-watch menu
           'mid240': 'fr945', 'mid240nw': 'fenix5plus', 'mid218': 'fenix5s', 'midlcd': 'venusq',
           'midnoburn': 'd2charlie'}
REPS = list(CLASSES)
LANGS = {'eng': 4, 'rus': 15, 'ukr': 36}             # position in the simulator's language menu

# name, option overrides (property key -> value; everything else is the default),
# aod = force the always-on frame, worst = longest plausible values everywhere,
# nice = a believable day (the pictures of the documentation; see DOCS below),
# live = the charts read the simulator's own history instead of fixed values (their loaders run),
# sleep = the watch is in low power (on MIP the whole face, redrawn once a minute),
# devices = sizes the case runs on (default: 47 only), lang = watch language (default: eng).
# Other watches than the Epix sizes run the cases marked ALL (see runs_on).
# Cases in another language go last: each language switch restarts the simulator.
# The cases were written against the "Full" layout, the default until 1.6.0: they keep it (FORMER)
# unless they name a layout. Only those marked 'defaults' show what a first install shows.
FORMER = {'layout': 0}
CASES = [
    {'name': 'default', 'config': {}, 'defaults': True, 'devices': ALL},
    {'name': 'full', 'config': {}, 'devices': ALL},
    {'name': 'health', 'config': {'theme': 3, 'topArc': 2, 'bottomArc': 2, 'chart': 1,
                                  'slot4': 8, 'slot5': 7, 'slot6': 5}},
    {'name': 'large', 'config': {'theme': 2, 'layout': 1, 'slot1': 3, 'slot2': 4, 'slot3': 5,
                                 'slot4': 6, 'slot5': 8, 'slot6': 9}, 'devices': ALL},
    {'name': 'minimal', 'config': {'theme': 1, 'icons': 1, 'layout': 2, 'seconds': 0, 'topArc': 1,
                                   'slot1': 0, 'slot2': 3, 'slot3': 13}, 'devices': ALL},
    {'name': 'misc', 'config': {'theme': 4, 'topArc': 3, 'bottomArc': 4, 'chart': 3, 'slot1': 10,
                                'slot2': 11, 'slot3': 12, 'slot4': 13, 'slot5': 9, 'slot6': 6}},
    {'name': 'two-charts', 'config': {'layout': 3}, 'devices': ALL},
    {'name': 'big-chart', 'config': {'layout': 4, 'chartStyle': 2, 'chartColor': 1}, 'devices': ALL},
    {'name': 'chart-line', 'config': {'chart': 2, 'chartStyle': 1, 'chartColor': 1, 'chartLabels': 1}},
    {'name': 'chart-forecast', 'config': {'layout': 4, 'chart': 12, 'chartLabels': 1}},
    {'name': 'chart-daily', 'config': {'layout': 3, 'chart': 3, 'chart2': 10, 'chartColor': 1, 'chartStyle': 1}},
    {'name': 'chart-zones', 'config': {'layout': 3, 'chart': 1, 'chart2': 7, 'chartColor': 1, 'chartLabels': 1,
                                       'chartStyle': 2}},
    {'name': 'chart-plain', 'config': {'chart': 6, 'chartLabels': 2, 'chartColor': 2, 'theme': 1}},
    {'name': 'chart-rotate', 'config': {'chartRotate': 2, 'chartPos': 1}},   # lands on the third favourite
    {'name': 'worst-chart', 'config': {'chart': 5}, 'worst': True, 'devices': ALL},
    {'name': 'worst-two-charts', 'config': {'layout': 3, 'chart': 4, 'chart2': 5}, 'worst': True, 'devices': ALL},
    {'name': 'worst-big-chart', 'config': {'layout': 4, 'chart': 4, 'chartLabels': 1}, 'worst': True,
     'devices': ALL},
    {'name': 'three-rows', 'config': {'layout': 5}, 'devices': ALL},
    {'name': 'rows-chart', 'config': {'layout': 6}, 'devices': ALL},
    {'name': 'pair-rows', 'config': {'layout': 7}, 'devices': ALL},
    {'name': 'worst-rows-chart', 'config': {'layout': 6, 'slot1': 3, 'slot2': 4, 'slot3': 5, 'slot4': 7, 'slot5': 8,
                                            'slot6': 9, 'slot7': 18, 'slot8': 25, 'slot9': 19},
     'worst': True, 'devices': ALL},
    {'name': 'worst-rows-chart-b', 'config': {'layout': 6, 'arcText': 0, 'chart': 5, 'chartLabels': 1, 'slot1': 20,
                                              'slot2': 25, 'slot3': 30, 'slot4': 26, 'slot5': 28, 'slot6': 22,
                                              'slot7': 19, 'slot8': 23, 'slot9': 18},
     'worst': True, 'devices': ALL},
    {'name': 'worst-pair-rows', 'config': {'layout': 7, 'chart': 4, 'chart2': 5, 'slot1': 0, 'slot2': 3, 'slot3': 4,
                                           'slot4': 5, 'slot5': 7, 'slot6': 9}, 'worst': True, 'devices': ALL},
    {'name': 'worst-pair-rows-b', 'config': {'layout': 7, 'arcText': 0, 'topRow': 1, 'arcWidth': 2, 'chart': 4,
                                             'chart2': 5}, 'worst': True, 'devices': ALL},
    {'name': 'worst-aod-rows-chart', 'config': {'layout': 6, 'aod': 3, 'slot1': 3, 'slot2': 4, 'slot3': 5, 'slot4': 7,
                                                'slot5': 8, 'slot6': 9, 'slot7': 18, 'slot8': 25, 'slot9': 19},
     'worst': True, 'aod': True, 'devices': ALL},
    {'name': 'worst-aod-pair-rows', 'config': {'layout': 7, 'aod': 3, 'chart': 4, 'chart2': 5}, 'worst': True,
     'aod': True, 'devices': ALL},
    # three rows and two charts (layout 8), the default since 1.6.0
    {'name': 'rows-pair', 'config': {'layout': 8}, 'devices': ALL},
    {'name': 'worst-rows-pair', 'config': {'layout': 8, 'chart': 4, 'chart2': 5, 'slot1': 3, 'slot2': 4, 'slot3': 5,
                                           'slot4': 7, 'slot5': 8, 'slot6': 9, 'slot7': 18, 'slot8': 25, 'slot9': 19},
     'worst': True, 'devices': ALL},
    {'name': 'worst-rows-pair-b', 'config': {'layout': 8, 'arcText': 0, 'topRow': 1, 'arcWidth': 2, 'chart': 4,
                                             'chart2': 5, 'chartLabels': 1, 'slot1': 20, 'slot2': 25, 'slot3': 30,
                                             'slot4': 26, 'slot5': 28, 'slot6': 22, 'slot7': 19, 'slot8': 23,
                                             'slot9': 18}, 'worst': True, 'devices': ALL},
    {'name': 'worst-rows-pair-c', 'config': {'layout': 8, 'timeFont': 5, 'timeSize': 2, 'chartStyle': 2},
     'worst': True, 'devices': ALL},
    {'name': 'worst-aod-rows-pair', 'config': {'layout': 8, 'aod': 3, 'chart': 4, 'chart2': 5, 'slot1': 3,
                                               'slot2': 4, 'slot3': 5, 'slot4': 7, 'slot5': 8, 'slot6': 9,
                                               'slot7': 18, 'slot8': 25, 'slot9': 19},
     'worst': True, 'aod': True, 'devices': ALL},
    {'name': 'fields-a', 'config': {'layout': 5, 'slot1': 14, 'slot2': 15, 'slot3': 16, 'slot4': 17, 'slot5': 18,
                                    'slot6': 19, 'slot7': 20, 'slot8': 21, 'slot9': 22}},
    {'name': 'fields-b', 'config': {'layout': 5, 'slot1': 23, 'slot2': 24, 'slot3': 25, 'slot4': 26, 'slot5': 27,
                                    'slot6': 28, 'slot7': 29, 'slot8': 30, 'slot9': 31, 'tzOffset': 7}},
    {'name': 'fields-state', 'config': {'stateColor': 1, 'showUnits': 0, 'slot4': 15, 'slot5': 32, 'slot6': 13}},
    {'name': 'worst-three-rows', 'config': {'layout': 5, 'slot1': 3, 'slot2': 4, 'slot3': 5, 'slot4': 7, 'slot5': 8,
                                            'slot6': 9, 'slot7': 18, 'slot8': 25, 'slot9': 19},
     'worst': True, 'devices': ALL},
    {'name': 'worst-fields', 'config': {'layout': 5, 'slot1': 20, 'slot2': 25, 'slot3': 30, 'slot4': 26, 'slot5': 28,
                                        'slot6': 22, 'slot7': 19, 'slot8': 23, 'slot9': 18},
     'worst': True, 'devices': ALL},
    {'name': 'look-a', 'config': {'theme': 12, 'customColor': '#33DDAA', 'timeFont': 1, 'minuteColor': 1,
                                  'dateFormat': 2, 'arcStyle': 1, 'topRow': 1, 'weatherExtra': 1, 'topArc': 4,
                                  'bottomArc': 5}},
    {'name': 'look-b', 'config': {'theme': 7, 'timeFont': 2, 'timeSize': 1, 'minuteColor': 3, 'leadingZero': 0,
                                  'dateFormat': 1, 'arcWidth': 2, 'topRow': 2, 'weatherExtra': 2, 'tzOffset': 20,
                                  'topArc': 5, 'bottomArc': 6}},
    {'name': 'look-c', 'config': {'theme': 9, 'timeFont': 3, 'timeSize': 2, 'minuteColor': 2, 'dateFormat': 3,
                                  'arcWidth': 1, 'arcStyle': 1, 'topRow': 3, 'weatherExtra': 3, 'bottomArc': 7}},
    {'name': 'look-d', 'config': {'theme': 5, 'topRow': 4, 'weatherExtra': 4, 'timeSize': 2, 'layout': 1}},
    {'name': 'look-e', 'config': {'timeFont': 4, 'theme': 8}},
    {'name': 'look-f', 'config': {'timeFont': 5, 'theme': 3, 'layout': 3}},
    {'name': 'look-g', 'config': {'timeFont': 6, 'theme': 5, 'layout': 5}},
    {'name': 'look-h', 'config': {'timeFont': 7, 'theme': 6, 'layout': 4}},
    {'name': 'worst-look-c', 'config': {'timeFont': 5, 'timeSize': 2, 'layout': 6}, 'worst': True, 'devices': ALL},
    {'name': 'worst-look-d', 'config': {'timeFont': 7, 'timeSize': 2, 'layout': 7, 'arcText': 0}, 'worst': True,
     'devices': ALL},
    {'name': 'worst-look-e', 'config': {'timeFont': 6, 'timeSize': 2, 'layout': 2}, 'worst': True, 'devices': ALL},
    {'name': 'worst-look-f', 'config': {'timeFont': 4, 'timeSize': 2, 'layout': 1}, 'worst': True, 'devices': ALL},
    {'name': 'worst-look', 'config': {'timeFont': 2, 'timeSize': 2, 'dateFormat': 3, 'arcWidth': 2, 'arcStyle': 1,
                                      'topRow': 1, 'weatherExtra': 2, 'minuteColor': 2},
     'worst': True, 'devices': ALL},
    {'name': 'worst-look-b', 'config': {'timeFont': 1, 'timeSize': 2, 'dateFormat': 3, 'arcWidth': 2, 'topRow': 2,
                                        'weatherExtra': 3, 'tzOffset': 0, 'layout': 5}, 'worst': True, 'devices': ALL},
    # the rows by the arcs follow them by default; these keep the straight rows covered
    {'name': 'straight', 'config': {'arcText': 0}, 'devices': ALL},
    {'name': 'straight-b', 'config': {'arcText': 0, 'layout': 3, 'topRow': 1, 'theme': 1}},
    {'name': 'straight-c', 'config': {'arcText': 0, 'layout': 5, 'topRow': 2, 'tzOffset': 20, 'arcWidth': 2}},
    {'name': 'straight-d', 'config': {'arcText': 0, 'layout': 1, 'topRow': 3, 'arcStyle': 1}},
    # the battery row of an ordinary day ("78% 9d", 3 notifications), which the full battery of the others never shows
    {'name': 'straight-day', 'config': {'arcText': 0}, 'nice': True, 'devices': ALL},
    {'name': 'worst-straight', 'config': {'arcText': 0}, 'worst': True, 'devices': ALL},
    {'name': 'worst-straight-b', 'config': {'arcText': 0, 'layout': 4, 'topRow': 1, 'arcWidth': 2, 'chart': 5},
     'worst': True, 'devices': ALL},
    {'name': 'worst-straight-c', 'config': {'arcText': 0, 'layout': 5, 'slot1': 3, 'slot2': 4, 'slot3': 5, 'slot4': 7,
                                            'slot5': 8, 'slot6': 9, 'slot7': 18, 'slot8': 25, 'slot9': 19},
     'worst': True, 'devices': ALL},
    {'name': 'worst-aod-straight', 'config': {'arcText': 0, 'aod': 3}, 'worst': True, 'aod': True},
    {'name': 'saver', 'config': {'saver': 1, 'battery': 12.0}},              # no seconds, low battery icon
    {'name': 'aod-time', 'config': {'aod': 0}, 'aod': True},
    {'name': 'aod-fields', 'config': {'aod': 1}, 'aod': True},
    {'name': 'aod-time-only', 'config': {'aod': 2, 'theme': 2}, 'aod': True},
    {'name': 'aod-full', 'config': {'aod': 3}, 'aod': True},
    {'name': 'aod-full-low', 'config': {'aod': 3, 'aodLevel': 0, 'layout': 3}, 'aod': True},
    {'name': 'aod-off', 'config': {'aod': 4}, 'aod': True},
    {'name': 'worst', 'config': {'slot1': 0, 'slot2': 3, 'slot3': 4, 'slot4': 5, 'slot5': 7, 'slot6': 9},
     'worst': True, 'devices': ALL},
    {'name': 'worst-large', 'config': {'layout': 1, 'slot1': 3, 'slot2': 4, 'slot3': 5, 'slot4': 7, 'slot5': 8,
                                       'slot6': 9}, 'worst': True, 'devices': ALL},
    {'name': 'worst-minimal', 'config': {'layout': 2, 'slot1': 3, 'slot2': 7, 'slot3': 4}, 'worst': True,
     'devices': ALL},
    {'name': 'worst-aod', 'config': {'aod': 1, 'slot1': 3, 'slot2': 7, 'slot3': 4}, 'worst': True, 'aod': True},
    {'name': 'worst-aod-full', 'config': {'aod': 3, 'slot1': 0, 'slot2': 3, 'slot3': 4, 'slot4': 5, 'slot5': 7,
                                          'slot6': 9}, 'worst': True, 'aod': True, 'devices': ALL},
    {'name': 'worst-aod-pair', 'config': {'aod': 3, 'layout': 3, 'chart': 4, 'chart2': 5}, 'worst': True,
     'aod': True, 'devices': ALL},
    {'name': 'worst-aod-big', 'config': {'aod': 3, 'layout': 4, 'chartStyle': 2}, 'worst': True, 'aod': True,
     'devices': ALL},
    {'name': 'worst-aod-large', 'config': {'aod': 3, 'layout': 1, 'slot1': 3, 'slot2': 4, 'slot3': 5, 'slot4': 7,
                                           'slot5': 8, 'slot6': 9}, 'worst': True, 'aod': True},
    {'name': 'worst-night', 'config': {'night': 1}, 'worst': True},           # 20:08 is after sunset
    {'name': 'worst-night-aod', 'config': {'night': 3, 'aod': 3}, 'worst': True, 'aod': True},
    {'name': 'worst-status', 'config': {'stMove': 1, 'stPhone': 0, 'holdFields': 0}, 'worst': True},
    {'name': 'worst-no-status', 'config': {'stPhone': 0, 'stDnd': 0, 'stSleep': 0, 'stAlarm': 0}, 'worst': True},
    # every measure added to the arcs in 1.8.0, on each arc it was added to; then the longest values,
    # and the empty track of a watch without the reading. The battery is full because the straight
    # battery row of a nice day ("78% 9d", 3 notifications) broke the limit on ten classes until 1.8.0,
    # whatever the arcs show: straight-day covers that row now.
    {'name': 'arcs-floors-heart', 'config': {'topArc': 7, 'bottomArc': 8, 'battery': 100.0},
     'nice': True, 'devices': ALL},
    {'name': 'arcs-move-recovery', 'config': {'topArc': 8, 'bottomArc': 9, 'battery': 100.0, 'status': 1}, 'nice': True,
     'devices': ALL},
    {'name': 'arcs-heart-rain', 'config': {'topArc': 9, 'bottomArc': 10, 'battery': 100.0},
     'nice': True, 'devices': ALL},
    {'name': 'arcs-recovery-humidity', 'config': {'topArc': 10, 'bottomArc': 11, 'battery': 100.0},
     'nice': True, 'devices': ALL},
    {'name': 'arcs-rain-uv', 'config': {'topArc': 11, 'bottomArc': 12, 'battery': 100.0}, 'nice': True, 'devices': ALL},
    {'name': 'arcs-humidity', 'config': {'topArc': 12, 'bottomArc': 4, 'battery': 100.0}, 'nice': True, 'devices': ALL},
    {'name': 'arcs-uv', 'config': {'topArc': 13, 'bottomArc': 4, 'battery': 100.0}, 'nice': True, 'devices': ALL},
    {'name': 'arcs-missing-a', 'config': {'topArc': 9, 'bottomArc': 9, 'battery': 100.0, 'missing': 1},
     'nice': True, 'devices': ALL},
    {'name': 'arcs-missing-b', 'config': {'topArc': 11, 'bottomArc': 11, 'battery': 100.0, 'missing': 1}, 'nice': True,
     'devices': ALL},
    {'name': 'arcs-missing-c', 'config': {'topArc': 13, 'bottomArc': 8, 'battery': 100.0, 'missing': 1},
     'nice': True, 'devices': ALL},
    {'name': 'worst-arcs-a', 'config': {'topArc': 9, 'bottomArc': 9}, 'worst': True, 'devices': ALL},
    {'name': 'worst-arcs-b', 'config': {'topArc': 13, 'bottomArc': 11, 'arcWidth': 2, 'arcStyle': 1}, 'worst': True,
     'devices': ALL},
    # the size of the data fields (1.8.0): smaller and larger in every layout, by turns, so that the
    # fonts change while the face runs; then the longest values, which bring the rows back down, and
    # the whole face in always-on
    *[{'name': f'size-{size}-{name}', 'config': {'layout': layout, 'fieldSize': value, 'battery': 100.0},
       'nice': True, 'devices': ALL}
      for layout, name in enumerate(['full', 'fields', 'minimal', 'two', 'big', 'rows', 'rows-chart', 'pair-rows',
                                     'rows-pair'])
      for value, size in ((2, 'larger'), (1, 'smaller'))],
    {'name': 'worst-size-full', 'config': {'fieldSize': 2, 'slot1': 0, 'slot2': 3, 'slot3': 4, 'slot4': 5, 'slot5': 7,
                                           'slot6': 9}, 'worst': True, 'devices': ALL},
    {'name': 'worst-size-two', 'config': {'layout': 3, 'fieldSize': 2, 'chart': 4, 'chart2': 5}, 'worst': True,
     'devices': ALL},
    {'name': 'worst-size-big', 'config': {'layout': 4, 'fieldSize': 2, 'chart': 4, 'arcText': 0, 'topRow': 1,
                                          'arcWidth': 2}, 'worst': True, 'devices': ALL},
    {'name': 'worst-size-rows', 'config': {'layout': 5, 'fieldSize': 2, 'slot1': 3, 'slot2': 4, 'slot3': 5, 'slot4': 7,
                                           'slot5': 8, 'slot6': 9, 'slot7': 18, 'slot8': 25, 'slot9': 19},
     'worst': True, 'devices': ALL},
    {'name': 'worst-size-rows-chart', 'config': {'layout': 6, 'fieldSize': 2, 'timeSize': 2, 'timeFont': 5},
     'worst': True, 'devices': ALL},
    {'name': 'worst-size-pair-rows', 'config': {'layout': 7, 'fieldSize': 2, 'chart': 4, 'chart2': 5, 'arcText': 0,
                                                'arcWidth': 2}, 'worst': True, 'devices': ALL},
    {'name': 'worst-size-rows-pair', 'config': {'layout': 8, 'fieldSize': 2, 'chart': 4, 'chart2': 5, 'slot1': 3,
                                                'slot2': 4, 'slot3': 5, 'slot4': 7, 'slot5': 8, 'slot6': 9,
                                                'slot7': 18, 'slot8': 25, 'slot9': 19}, 'worst': True, 'devices': ALL},
    # short values, so that the rows stay at the large size: the most light an always-on frame can hold
    {'name': 'size-aod-full', 'config': {'aod': 3, 'fieldSize': 2, 'timeSize': 2}, 'nice': True, 'aod': True,
     'devices': ALL},
    {'name': 'size-aod-rows', 'config': {'layout': 5, 'aod': 3, 'fieldSize': 2, 'timeSize': 2}, 'nice': True,
     'aod': True, 'devices': ALL},
    {'name': 'size-aod-rows-pair', 'config': {'layout': 8, 'aod': 3, 'fieldSize': 2, 'timeSize': 2}, 'nice': True,
     'aod': True, 'devices': ALL},
    {'name': 'worst-size-aod', 'config': {'aod': 3, 'fieldSize': 2}, 'worst': True, 'aod': True, 'devices': ALL},
    # What the watch lacks must not crash the face (fr70 has no floors, vivoactive6 no barometer).
    # Every watch but the Epix sizes runs them: the simulator's history is not fixed, so on the
    # Epix --compare would count its changes.
    {'name': 'charts-sensors', 'config': {'layout': 3, 'chart': 4, 'chart2': 5}, 'live': True, 'devices': []},
    {'name': 'charts-daily', 'config': {'layout': 3, 'chart': 6, 'chart2': 8}, 'live': True, 'devices': []},
    # the large font beside two charts of history (the 96 and 112 KB watches keep the normal size there)
    {'name': 'charts-larger', 'config': {'layout': 3, 'fieldSize': 2, 'chart': 0, 'chart2': 1}, 'live': True,
     'devices': []},
    # A day of history, in each layout with two charts: the watch hands over all of it in one piece,
    # and for Body Battery and stress that is more than a 96 KB watch has beside the face's fonts.
    *[{'name': f'charts-day-{name}-{pair}', 'config': {'layout': layout, 'chartSpan': 3, 'chart': a, 'chart2': b},
       'live': True, 'devices': []}
      for layout, name in ((3, 'two'), (7, 'pair-rows'), (8, 'rows-pair'))
      for pair, a, b in (('heart', 0, 1), ('stress', 2, 4), ('body', 1, 2))],
    # A MIP watch in low power: the whole face, but no seconds. (On AMOLED this is the always-on
    # frame, which the aod cases cover on the Epix.)
    {'name': 'sleep', 'config': {}, 'sleep': True, 'devices': []},
    {'name': 'sleep-ref', 'config': {'seconds': 0}, 'sleep': True, 'devices': []},   # must be the same picture
    {'name': 'worst-rus', 'config': {'layout': 1, 'slot1': 7, 'slot2': 4, 'slot3': 8, 'slot4': 10, 'slot5': 9,
                                     'slot6': 3}, 'worst': True, 'lang': 'rus', 'devices': ALL},
    {'name': 'worst-ukr', 'config': {'layout': 1, 'slot1': 7, 'slot2': 4, 'slot3': 8, 'slot4': 10, 'slot5': 9,
                                     'slot6': 3}, 'worst': True, 'lang': 'ukr', 'devices': ALL},
]


# The pictures of the documentation (tools/docs.py crops them into docs/img). They run only
# when asked for: tools/check.py OUT --only 'doc-*'
DOCS = [
    ('default', {}),                                        # what a first install shows
    ('full', {}),
    ('two-charts', {'layout': 3, 'theme': 1}),
    ('big-chart', {'layout': 4, 'theme': 6, 'chartStyle': 2, 'chartColor': 1}),
    ('three-rows', {'layout': 5, 'theme': 3, 'slot4': 4, 'slot5': 3, 'slot6': 5, 'slot7': 14, 'slot8': 15, 'slot9': 9}),
    ('rows-chart', {'layout': 6, 'theme': 9, 'slot7': 6, 'slot8': 7, 'slot9': 9}),
    ('pair-rows', {'layout': 7, 'theme': 7}),
    ('large', {'layout': 1, 'theme': 5}),
    ('minimal', {'layout': 2, 'theme': 8, 'seconds': 0, 'slot2': 3, 'slot3': 13, 'topArc': 1}),
    ('forecast', {'layout': 4, 'chart': 12, 'chartLabels': 1}),
    ('zones', {'chart': 2, 'chartStyle': 1, 'chartColor': 1, 'chartLabels': 1}),
    ('daily', {'layout': 3, 'chart': 3, 'chart2': 10, 'chartColor': 1}),
    ('fields', {'layout': 5, 'slot1': 22, 'slot2': 23, 'slot3': 24, 'slot4': 25, 'slot5': 26, 'slot6': 27,
                'slot7': 28, 'slot8': 30, 'slot9': 31, 'tzOffset': 7}),
    ('state', {'stateColor': 1, 'slot4': 15, 'slot6': 13}),
    ('look-custom', {'theme': 12, 'customColor': '#33DDAA', 'timeFont': 1, 'minuteColor': 1, 'dateFormat': 2,
                     'arcStyle': 1, 'topRow': 1, 'weatherExtra': 1, 'topArc': 4, 'bottomArc': 5}),
    ('look-purple', {'theme': 7, 'timeFont': 2, 'minuteColor': 3, 'leadingZero': 0, 'dateFormat': 1, 'arcWidth': 2,
                     'topRow': 2, 'weatherExtra': 2, 'tzOffset': 20, 'topArc': 5, 'bottomArc': 6}),
    ('look-mint', {'theme': 9, 'timeFont': 3, 'timeSize': 2, 'minuteColor': 2, 'dateFormat': 3, 'arcWidth': 1,
                   'arcStyle': 1, 'topRow': 3, 'weatherExtra': 3}),
    ('look-serif', {'timeFont': 7, 'theme': 11}),
    ('look-slab', {'timeFont': 6, 'theme': 5}),
    ('look-round', {'timeFont': 5, 'theme': 8}),
    ('look-classic', {'timeFont': 4, 'theme': 0}),
    ('straight', {'arcText': 0, 'theme': 1, 'topRow': 1}),
    ('status', {'status': 1, 'theme': 2}),
    ('saver', {'saver': 2, 'battery': 14.0}),
    ('night', {'night': 1, 'hour': 22}),
    ('aod-time', {'aod': 0}, True),
    ('aod-fields', {'aod': 1}, True),
    ('aod-full', {'aod': 3}, True),
    ('aod-full-two-charts', {'aod': 3, 'layout': 3, 'theme': 1}, True),
]
CASES += [{'name': 'doc-' + d[0], 'config': d[1], 'nice': True, 'aod': len(d) > 2, 'defaults': d[0] == 'default'}
          for d in DOCS]
# ... and one of each preset, as the options table defines them
_PRESETS = json.load(open(os.path.join(ROOT, 'tools', 'options.json'), encoding='utf-8'))['presets']
CASES += [{'name': 'doc-preset-' + name, 'config': {k: int(v) for k, v in _PRESETS[i].items()}, 'nice': True}
          for i, name in ((2, 'health'), (3, 'active'), (4, 'minimal'))]


def selected(name, only):
    """A case runs when named (a trailing * matches a prefix); unnamed, all but the doc pictures."""
    if name == 'sleep-ref' and selected('sleep', only):
        return True
    if not only:
        return not name.startswith('doc-')
    return any(name == o or (o.endswith('*') and name.startswith(o[:-1])) for o in only)


def device_id(dev):
    return DEVICES.get(dev) or CLASSES.get(dev) or dev


def device_file(dev, name):
    return json.load(open(os.path.join(CIQ, 'Devices', device_id(dev), name)))


def runs_on(case, dev, only, mip):
    """Whether a case runs on a watch. The Epix sizes run what the case lists. Any other watch
    runs the cases marked ALL; those in another language (each switch restarts the simulator) and
    those of the 47 mm only when named in --only in full. MIP watches have no always-on frame."""
    if case.get('aod') and mip:
        return False
    if case.get('sleep') and not mip:
        return False                           # on AMOLED that is the always-on frame
    if dev in DEVICES:
        return dev in case.get('devices', ['47'])
    if 'lang' in case or 'devices' not in case:
        return case['name'] in only
    return True


def parts(batch, dev):
    """The cases of one test app. It keeps a table of them in the memory of the watch, about 35 bytes
    each, which the watch build has not: on the watches with 96 and 112 KB a hundred cases took the
    room of the face itself, so there they go into apps of a few."""
    limit = next(a['memoryLimit'] for a in device_file(dev, 'compiler.json')['appTypes'] if a['type'] == 'watchFace')
    size = 32 if limit <= 112 * 1024 else len(batch) or 1
    return [batch[i:i + size] for i in range(0, len(batch), size)]


def toolbox(cmd):
    return subprocess.run(BOX + ['bash', '-c', cmd], capture_output=True, text=True)


def simulator_runs():
    return subprocess.run(['pgrep', '-x', 'simulator'], capture_output=True).returncode == 0


def stop_simulator():
    for name in ('simulator', 'openbox', 'Xvfb'):
        subprocess.run(['pkill', '-x', name])
    time.sleep(3)
    for _ in range(60):                        # under load it takes longer, and would pass for a running one
        if not simulator_runs():
            break
        time.sleep(0.5)


def ensure_simulator(lang='eng'):
    """Starts the simulator if it is not running; restarts it when the language has to change."""
    ini = os.path.join(CIQ, 'simulator.ini')
    lines = open(ini).read().splitlines() if os.path.exists(ini) else []
    want = f'Language={LANGS[lang]}'
    if want not in lines:
        stop_simulator()
        with open(ini, 'w') as f:
            f.write('\n'.join([l for l in lines if not l.startswith('Language=')] + [want]) + '\n')
    if simulator_runs():
        return
    for _ in range(3):
        # openbox: without a window manager the simulator's menus and dialogs do not paint
        subprocess.Popen(BOX + ['bash', '-c',
                                'Xvfb :99 -screen 0 1500x1400x24 -nolisten tcp & sleep 1; DISPLAY=:99 openbox & '
                                f"env -u WAYLAND_DISPLAY DISPLAY=:99 GDK_BACKEND=x11 '{SDK}/bin/simulator'"],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        time.sleep(8)
        for _ in range(40):
            # it listens, where monkeydo looks for it: on port 1234, or on one of the next while the
            # connection to the simulator before it still holds that (for a minute after a restart)
            if re.search(r':04D[2-9A-F] \S+ 0A ', open('/proc/net/tcp').read()):
                return
            time.sleep(0.5)
        # once in a while it does not come up, and the run would wait two minutes for the app
        print('the simulator did not come up: once more', flush=True)
        stop_simulator()


HOLD = 600          # ms a case stays on screen after the app reported it
FIRST_HOLD = 3000   # the first one waits for the window to be parked


def write_preset(batch, ids):
    """The cases the test app walks through: demo/resources/cases.xml holds them, one JSON
    resource each, so that only the case on screen takes memory; demo/DemoPreset.mc loads them."""
    rows = []
    for case, case_id in zip(batch, ids):
        flags = ((1 if case.get('worst') else 0) | (2 if case.get('nice') else 0) | (4 if case.get('aod') else 0)
                 | (8 if case.get('live') else 0) | (16 if case.get('sleep') else 0))
        config = case['config'] if case.get('defaults') else {**FORMER, **case['config']}
        rows.append(f'    <jsonData id="case{len(rows)}">{json.dumps([case_id, flags, config])}</jsonData>\n')
    os.makedirs(os.path.join(ROOT, 'demo', 'resources'), exist_ok=True)
    with open(os.path.join(ROOT, 'demo', 'resources', 'cases.xml'), 'w') as f:
        f.write('<resources>\n' + ''.join(rows) + '</resources>\n')
    with open(os.path.join(ROOT, 'demo', 'DemoPreset.mc'), 'w') as f:
        f.write('import Toybox.Lang;\nimport Toybox.WatchUi;\n\n'
                '// Written by tools/check.py: the test cases of one run. Not part of the watch build.\n'
                'module DemoPreset {\n'
                f'    const HOLD = {HOLD};\n'
                f'    const FIRST_HOLD = {FIRST_HOLD};\n\n'
                '    // [id, flags (1 worst, 2 nice, 4 always-on, 8 live charts, 16 low power), options that differ from the defaults]\n'
                '    function load(index) {\n'
                '        var cases = [' + ', '.join(f'Rez.JsonData.case{i}' for i in range(len(rows))) + '];\n'
                '        return index < cases.size() ? WatchUi.loadResource(cases[index]) : null;\n'
                '    }\n'
                '}\n')


class Grabber:
    """Screenshots of the hidden display from one shell that stays open in the toolbox:
    starting a toolbox command for every picture would cost more than the picture."""

    def __init__(self):
        self.proc = subprocess.Popen(
            BOX + ['bash', '-c',
             'export DISPLAY=:99; while read -r f; do xwd -root -silent -out "$f"; echo ok; done'],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)

    def shot(self, path):
        self.proc.stdin.write(path + '\n')
        self.proc.stdin.flush()
        return self.proc.stdout.readline().strip() == 'ok'

    def close(self):
        self.proc.stdin.close()
        self.proc.wait(timeout=10)


def compile_app(jungle, device, prg, root=ROOT):
    """Builds a release version; returns the errors, or None. One monkeyc at a time on the whole
    computer: several in parallel failed now and then with a false "critical error"."""
    lock = os.open(os.path.dirname(CIQ), os.O_RDONLY)
    try:
        fcntl.flock(lock, fcntl.LOCK_EX)
        build = subprocess.run([f'{SDK}/bin/monkeyc', '-f', jungle, '-d', device, '-o', prg,
                                '-y', KEY, '-w', '-r', '-O', '3z'], cwd=root, capture_output=True, text=True)
    finally:
        os.close(lock)
    out = build.stdout + build.stderr
    if 'BUILD SUCCESSFUL' not in out:
        return '\n'.join(l for l in out.splitlines() if 'ERROR' in l) or out[-500:]


def park_window():
    toolbox("export DISPLAY=:99; xdotool windowmove $(xdotool search --name 'CIQ Simulator' | tail -1) "
            "2 40; sleep 0.7")


def finish(xwd, png, loc, arc_scale):
    """Runs in a worker: crops the screen out of the grab and measures it."""
    # with the window parked at (2,40) the screen starts at the device image offset + (4,86)
    w, h = loc['width'], loc['height']
    subprocess.run(['magick', f'xwd:{xwd}', '-crop',
                    f"{w + 24}x{h + 24}+{loc['x'] + 4 - 12}+{loc['y'] + 86 - 12}", '+repage', png],
                   check=True)
    os.remove(xwd)
    return measure(png, w, arc_scale, h)


def run_batch(batch, dev, out_dir, pool, retry=True):
    """Builds one test app that holds the cases, lets it walk through them and grabs each.
    Returns the results in the order of the batch (the measurements as futures)."""
    device = device_id(dev)
    ids = [f"{c['name']}-{dev}" for c in batch]
    ensure_simulator(batch[0].get('lang', 'eng'))
    write_preset(batch, ids)
    prg = os.path.join(TMP, 'demo.prg')
    errors = compile_app('monkey.demo.jungle', device, prg)
    if errors is not None:
        sys.exit(f'{ids[0]}: build failed\n{errors}')

    subprocess.run(['pkill', '-f', 'monkeydodeux.MonkeyDoDeux'])
    log_path = os.path.join(TMP, 'run.log')
    with open(log_path, 'w') as log:
        subprocess.Popen([f'{SDK}/bin/monkeydo', prg, device], stdout=log, stderr=subprocess.STDOUT,
                         start_new_session=True)
    loc = device_file(dev, 'simulator.json')['display']['location']
    grab = Grabber()
    results = []
    again = []                                 # cases the app had left before their picture was taken
    k = 0
    deadline = time.time() + 120               # the simulator can take a while to switch devices
    while k < len(batch):
        time.sleep(0.03)
        lines = open(log_path).read().splitlines()
        if any('Error:' in l or 'Exception' in l for l in lines):
            grab.close()
            details = next((l for l in lines if 'Details:' in l), next(l for l in lines if 'Error:' in l or 'Exception' in l))
            at = next((l for l in lines if l.strip().startswith('- ')), '')
            if retry and not any('Out Of Memory' in l for l in lines):
                # once in a while the simulator fails right after a device switch: say so, keep the log,
                # and try the rest again afresh (with the cases still waiting for their picture). Out of
                # memory is never that: a watch hits it the same way after a few changes of settings.
                shutil.copy(log_path, os.path.join(out_dir, f'{ids[k]}-crash-1.log'))
                print(f"{ids[k]:<18} RETRY {details.strip()} {at.strip()}", flush=True)
                stop_simulator()
                return results + run_batch(batch[k:] + again, dev, out_dir, pool, retry=False)
            # it crashes again: report it (the log goes beside the pictures), go on with the next batch
            shutil.copy(log_path, os.path.join(out_dir, f'{ids[k]}-crash.log'))
            return results + [{'id': ids[k], 'crash': details.strip() + ' ' + at.strip()}]
        at = next((i for i, l in enumerate(lines) if l.startswith(f'DOBA-DEMO {ids[k]} ')), None)
        if at is None:
            if time.time() > deadline or any('app crash' in l for l in lines):
                break                          # hung, or a crash without details: once more below
            continue
        if k == 0:
            park_window()
        xwd = os.path.join(TMP, f'{ids[k]}.xwd')
        grab.shot(xwd)
        time.sleep(0.1)                        # the app's lines reach the log a moment late
        if any(l.startswith('DOBA-DEMO-NEXT') for l in open(log_path).read().splitlines()[at + 1:]):
            os.remove(xwd)
            again.append(batch[k])
        else:
            used = lines[at].split('mem=')[1].split('/')[0]
            png = os.path.join(out_dir, f'{ids[k]}.png')
            arc_scale = [1.0, 0.6, 1.5][batch[k]['config'].get('arcWidth', 0)]
            results.append({'id': ids[k], 'png': png, 'mem': int(used) / 1024, 'aod': bool(batch[k].get('aod')),
                            'measure': pool.submit(finish, xwd, png, loc, arc_scale)})
        k += 1
        deadline = time.time() + 30
    grab.close()
    rest = batch[k:]
    if rest:
        if not retry:
            sys.exit(f'{ids[k]}: the app never reported ready\n{open(log_path).read()}')
        stop_simulator()                       # the simulator sometimes hangs on a device switch
        results += run_batch(rest, dev, out_dir, pool, retry=False)
    for case in again:
        results += run_batch([case], dev, out_dir, pool)
    order = {c: i for i, c in enumerate(ids)}
    return sorted(results, key=lambda r: order[r['id']])


def measure(png, size, arc_scale=1.0, height=None):
    """Smallest distance (px) from content to an arc and to the screen edge, the mean luminance
    inside the screen as a percentage (what the always-on budget limits), and where the point
    closest to an arc is."""
    raw = subprocess.run(['magick', png, '-depth', '8', 'rgb:-'], capture_output=True, check=True).stdout
    side = size + 24
    # a rectangular screen shows the round face in its middle: measure against that circle
    height = height or size
    c = 12 + size / 2
    cy = 12 + height / 2
    radius = size / 2
    pen = size * 0.02 * arc_scale
    arc_r = radius - pen / 2 - 1
    inner = arc_r - pen / 2
    ends = [(arc_r * math.cos(math.radians(a)), -arc_r * math.sin(math.radians(a))) for a in (45, 135, 225, 315)]
    min_arc = min_edge = 999.0
    luma = 0.0
    at = None
    for y in range(height + 24):
        dy = y - cy
        for x in range(side):
            i = (y * side + x) * 3
            r, g, b = raw[i], raw[i + 1], raw[i + 2]
            dx = x - c
            rad = math.hypot(dx, dy)
            if rad > radius - 6:
                continue                       # bezel artwork of the simulator
            luma += (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255
            if max(r, g, b) < 40:
                continue
            ang = math.degrees(math.atan2(-dy, dx)) % 360
            in_sector = 44 <= ang <= 136 or 224 <= ang <= 316
            if in_sector and rad >= inner - 3:
                continue                       # the arc itself
            if in_sector and rad >= inner - 9 and abs(r - g) < 25 and abs(g - b) < 25 and 44 < ang < 136:
                continue                       # the time marker that rides on the top arc
            d = inner - rad if in_sector else min(math.hypot(dx - ex, dy - ey) for ex, ey in ends) - pen / 2
            if d < min_arc:
                min_arc, at = d, (x, y)
            min_edge = min(min_edge, radius - rad)
    return min_arc, min_edge, 100 * luma / (math.pi * (radius - 6) ** 2), at


def start_settings(text):
    """layout=3,chart=0 -> {'layout': 3, 'chart': 0}, the keys and values of tools/options.json"""
    spec = json.load(open(os.path.join(ROOT, 'tools', 'options.json'), encoding='utf-8'))
    keys = {o['key'] for group in spec['groups'] for o in group['options']}
    settings = {k: json.loads(v) for k, v in (pair.split('=') for pair in text.split(','))}
    if settings.keys() - keys:
        raise argparse.ArgumentTypeError(f"no such setting: {', '.join(settings.keys() - keys)}")
    return settings


def start_test(dev, out_dir, settings):
    """Starts the watch build twice with these settings, made the defaults in a copy of the checkout, and
    the simulator's own history. The test app cannot show this: it has other memory to spare, so it
    hides a face that stops there or stops itself. True when the face stopped or did not start."""
    copy = os.path.join(TMP, 'start')
    shutil.rmtree(copy, ignore_errors=True)
    shutil.copytree(ROOT, copy, ignore=lambda folder, names: [n for n in names if folder == ROOT and n in (
        '.git', '.claude', 'bin', 'build', 'demo', 'docs', 'store')])
    path = os.path.join(copy, 'tools', 'options.json')
    spec = json.load(open(path, encoding='utf-8'))
    for option in (o for group in spec['groups'] for o in group['options']):
        option['default'] = settings.get(option['key'], option['default'])
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(spec, f, ensure_ascii=False)
    subprocess.run([sys.executable, 'tools/gen.py'], cwd=copy, check=True, stdout=subprocess.DEVNULL)
    prg = os.path.join(TMP, 'start.prg')
    errors = compile_app('monkey.jungle', device_id(dev), prg, copy)
    if errors is not None:
        sys.exit(f'{dev}: build failed\n{errors}')

    failed = False
    for k in (1, 2):                           # the second one finds what the first one stored
        stop_simulator()
        ensure_simulator()
        log_path = os.path.join(out_dir, f'start-{k}-{dev}.log')
        with open(log_path, 'w') as log:
            subprocess.Popen([f'{SDK}/bin/monkeydo', prg, device_id(dev)], stdout=log,
                             stderr=subprocess.STDOUT, start_new_session=True)
        time.sleep(22)                         # a chart is read in a later frame than the first
        park_window()
        xwd = os.path.join(TMP, 'start.xwd')
        toolbox(f"DISPLAY=:99 xwd -root -silent -out '{xwd}'")
        luma = finish(xwd, os.path.join(out_dir, f'start-{k}-{dev}.png'),
                      device_file(dev, 'simulator.json')['display']['location'], 1.0)[2]
        text = ' '.join(open(log_path).read().split())
        if 'Error' in text or 'app crash' in text:
            result = 'STOPPED ' + text[:200]
        elif 'Unable to connect' in text or luma < 0.5:
            result = 'NOT STARTED: the simulator did not answer, run it again'
        else:
            result = 'runs'
        failed |= result != 'runs'
        print(f"{f'start-{k}-{dev}':<18} {result}", flush=True)
    return failed


# One watch, as the root of namespaces of its own: network (the simulator's port), processes
# (stop_simulator() goes by name), /tmp (the display), the simulator's settings, and the two folders of
# the checkout that run_batch() writes to. Java and ImageMagick are the host's, through /run/host.
# The end of the standard input ends it all: when the run is stopped, no simulator stays behind.
JOB = r'''
set -e
job=$1; root=$2; ciq=$3; out=$4; old=$5; shift 5
ip link set lo up
mkdir -p "$job"/{demo,check,tmp} "$root/demo"
mount -t tmpfs tmpfs "$job/tmp"
mkdir "$job"/tmp/{.X11-unix,ciq,ciq-work}
for d in "$out" "$old"; do             # these two are the caller's, in /tmp as well
    case $d in /tmp/*) mkdir -p "$job$d"; mount --bind "$d" "$job$d";; esac
done
mount --rbind "$job/tmp" /tmp
mount --bind "$job/demo" "$root/demo"
mount --bind "$job/check" "$root/build/check"
mount -t overlay overlay -o "lowerdir=$ciq,upperdir=/tmp/ciq,workdir=/tmp/ciq-work" "$ciq"
if [ -d "$job/../host" ]; then
    for d in /proc /tmp /home; do mount --rbind $d /run/host$d; done
    PATH=$job/../host:$PATH
fi
export JAVA_TOOL_OPTIONS="-Duser.home=$HOME"
exec 3<&0
python3 "$root/tools/check.py" "$out" --compare "$old" "$@" < /dev/null & check=$!
{ cat <&3 > /dev/null; kill $check; } &
wait $check
'''


def busy():
    """The share of the last ten seconds in which something waited for a processor, in percent."""
    try:
        return float(re.search(r'some avg10=([\d.]+)', open('/proc/pressure/cpu').read())[1])
    except OSError:
        return 0.0


def run_jobs(devices, jobs, out_dir, compare, options):
    """Checks each watch with a check.py of its own, several at a time; True when one failed."""
    free = int(re.search(r'MemAvailable: +(\d+)', open('/proc/meminfo').read())[1]) / 1048576
    fits = max(1, int((free - 3.5) / 0.6))     # GB: a job takes 0.6, the compiler and the others 3.5
    if fits < min(jobs, len(devices)):
        print(f'{free:.1f} GB of memory available: {fits} at a time', flush=True)
    jobs = min(jobs, fits)
    work = tempfile.mkdtemp(prefix='jobs-', dir=os.path.dirname(TMP))
    if BOX:
        os.mkdir(f'{work}/host')
        for tool in ('java', 'magick'):
            with open(f'{work}/host/{tool}', 'w') as f:
                f.write('#!/bin/sh\nexec chroot /run/host /bin/sh -c \'cd "$0" && exec "$@"\' "$PWD" '
                        f'{shutil.which(tool)} "$@"\n')
            os.chmod(f.name, 0o755)
    begin = time.time()
    waiting, running, bad = list(devices), {}, []
    try:
        while waiting or running:
            # A picture that comes late is taken again, with a build of its own, so too many jobs are
            # slower than few: one more only while the processors have room.
            if waiting and len(running) < jobs and (not running or busy() < 25):
                dev = waiting.pop(0)
                os.mkdir(f'{work}/{dev}')
                log = open(f'{work}/{dev}/log', 'w+')
                running[dev] = log, time.time(), subprocess.Popen(
                    BOX + ['unshare', '-rnmpf', '--mount-proc', '--kill-child',
                           'env', '--default-signal=INT,TERM', 'bash', '-c', JOB, 'job',
                           f'{work}/{dev}', ROOT, CIQ, out_dir, compare, '--devices', dev, *options],
                    stdin=subprocess.PIPE, stdout=log, stderr=subprocess.STDOUT)
                time.sleep(6)                  # what it adds has to show first
            for dev, (log, since, proc) in list(running.items()):
                if proc.poll() is None:
                    continue
                del running[dev]
                log.seek(0)
                print(log.read() + f'{dev}: {"FAILED" if proc.returncode else "passed"}, '
                      f'{time.time() - since:.0f} s, {len(waiting)} waiting', flush=True)
                if proc.returncode:
                    bad.append(dev)
            time.sleep(0.5)
    finally:
        for log, since, proc in running.values():
            proc.stdin.close()
            proc.wait()
        shutil.rmtree(work, ignore_errors=True)
    print(f'{len(devices)} watches, up to {jobs} at a time, {time.time() - begin:.0f} s: '
          + (f'FAILED {",".join(bad)}' if bad else 'all passed'))
    return bool(bad)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('out_dir')
    ap.add_argument('--devices', default='47,42,51')
    ap.add_argument('--only', default='')
    ap.add_argument('--compare', default='')
    ap.add_argument('--where', action='store_true')
    ap.add_argument('--jobs', type=int, default=0)
    ap.add_argument('--start', type=start_settings)
    args = ap.parse_args()
    out_dir = os.path.abspath(args.out_dir)
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(TMP, exist_ok=True)
    only = [n for n in args.only.split(',') if n]
    devices = list(dict.fromkeys(args.devices.split(',')))

    if args.jobs:
        options = ['--only', args.only] + ['--where'] * args.where
        if args.start:
            options += ['--start', ','.join(f'{k}={json.dumps(v)}' for k, v in args.start.items())]
        sys.exit(run_jobs(devices, args.jobs, out_dir, os.path.abspath(args.compare) if args.compare else '', options))
    if args.start:
        sys.exit(any([start_test(dev, out_dir, args.start) for dev in devices]))

    failed = False
    # three keep up with one simulator; the default of Python 3.10, fork, would hold the Grabber's pipe open
    pool = concurrent.futures.ProcessPoolExecutor(3, multiprocessing.get_context('forkserver'))
    for dev in devices:                       # grouped by size: switching devices is slow
        # MIP and LCD: no burn-in, so no always-on frame
        mip = device_file(dev, 'compiler.json')['displayType'] != 'amoled'
        cases = [c for c in CASES if runs_on(c, dev, only, mip) and selected(c['name'], only)]
        if not cases:
            print(f'{dev}: no case runs on this watch', flush=True)
            failed = True
            continue
        size = device_file(dev, 'simulator.json')['display']['location']['width']
        done = set()
        for lang in LANGS:                     # ... and by language: a switch restarts the simulator
            batch = [c for c in cases if c.get('lang', 'eng') == lang]
            for res in (r for part in parts(batch, dev) for r in run_batch(part, dev, out_dir, pool)):
                done.add(res['id'])
                if 'crash' in res:
                    print(f"{res['id']:<18} CRASH {res['crash']}", flush=True)
                    failed = True
                    continue
                arc, edge, luma, at = res['measure'].result()
                notes = []
                if res['aod']:
                    notes.append(f"luma {luma:.1f}%")
                    if luma > 8.0:
                        notes.append(f'FAILED: luma {luma:.2f} of 8')
                        failed = True
                else:
                    notes.append(f"arc {arc:.0f}px edge {edge:.0f}px" + (f" at {at}" if args.where else ''))
                    # 18 px and 12 px on the 416 px screen, the same share of the others
                    arc_min, edge_min = round(18 * size / 416), round(12 * size / 416)
                    if arc < arc_min or edge < edge_min:
                        notes.append(f'FAILED: arc {arc:.2f} of {arc_min}, edge {edge:.2f} of {edge_min}')
                        failed = True
                if args.compare:
                    old = os.path.join(args.compare, os.path.basename(res['png']))
                    if os.path.exists(old):
                        diff = subprocess.run(['magick', 'compare', '-metric', 'AE', old, res['png'], 'null:'],
                                              capture_output=True, text=True).stderr.split()[0]
                        notes.append(f'{diff} px differ')
                        failed |= float(diff) > 0
                print(f"{res['id']:<18} mem {res['mem']:5.1f}k  " + '  '.join(notes), flush=True)
        # a sleeping face is the day face without the seconds: compare it with one that has them off
        if f'sleep-{dev}' in done and f'sleep-ref-{dev}' in done:
            a, b = (os.path.join(out_dir, f'{n}-{dev}.png') for n in ('sleep', 'sleep-ref'))
            diff = subprocess.run(['magick', 'compare', '-metric', 'AE', a, b, 'null:'],
                                  capture_output=True, text=True).stderr.split()[0]
            if float(diff) > 0:
                print(f"{'sleep-' + dev:<18} {diff} px differ from the face without seconds", flush=True)
                failed = True
        # every case gets a line: one the app never showed (after a crash, say) is a failure too
        for case in cases:
            if f"{case['name']}-{dev}" not in done:
                print(f"{case['name'] + '-' + dev:<18} MISSING", flush=True)
                failed = True
    subprocess.run(['pkill', '-f', 'monkeydodeux.MonkeyDoDeux'])
    pool.shutdown()
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
