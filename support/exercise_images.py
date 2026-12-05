#!/usr/bin/env python3
#
# Usage: python3 support/exercise_images.py assets/images/exercises
#
# Draw the pictures of TimePod's break exercises: a white stick figure on
# the app's night blue, with the movement in the orange of the store
# banners. Each is drawn four times over and scaled down, which smooths
# the lines. The names match RaveExercise in lib/models/rave_exercise.dart.
import math, os, sys
from PIL import Image, ImageDraw

W, H, S = 480, 320, 4
BLUE, INK, MOVE = (46, 90, 136), (242, 245, 249), (245, 169, 58)
LINE = 12


def p(xy):
    return [(x * S, y * S) for x, y in xy]


class Pic:
    def __init__(self):
        self.im = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)
        self.d.rounded_rectangle([0, 0, W * S - 1, H * S - 1], 28 * S,
                                 fill=BLUE)

    def line(self, *xy, colour=INK, width=LINE):
        pts = p(xy)
        self.d.line(pts, fill=colour, width=width * S, joint='curve')
        r = width * S / 2
        for x, y in (pts[0], pts[-1]):
            self.d.ellipse([x - r, y - r, x + r, y + r], fill=colour)

    def head(self, x, y, r=24):
        self.d.ellipse(p([(x - r, y - r), (x + r, y + r)]), fill=INK)

    def ring(self, x, y, r, colour=INK, width=LINE):
        self.d.ellipse(p([(x - r, y - r), (x + r, y + r)]), outline=colour,
                       width=width * S)

    def arrow(self, *xy, colour=MOVE):
        self.line(*xy, colour=colour, width=8)
        (x0, y0), (x1, y1) = xy[-2], xy[-1]
        a = math.atan2(y1 - y0, x1 - x0)
        for da in (2.5, -2.5):
            self.line((x1, y1), (x1 + 20 * math.cos(a + da),
                                 y1 + 20 * math.sin(a + da)),
                      colour=colour, width=8)

    def arc(self, x, y, r, start, end, colour=MOVE):
        n = max(8, int(abs(end - start) / 8))
        pts = [(x + r * math.cos(math.radians(start + (end - start) * i / n)),
                y + r * math.sin(math.radians(start + (end - start) * i / n)))
               for i in range(n + 1)]
        self.arrow(*pts, colour=colour)

    def eye(self, x, y, w=70, open_=True):
        top = [(x - w + 2 * w * i / 20,
                y - (0.6 * w if open_ else 0) * math.sin(math.pi * i / 20))
               for i in range(21)]
        bot = [(x - w + 2 * w * i / 20, y + 0.6 * w * math.sin(math.pi * i / 20)
                * (1 if open_ else 0.35)) for i in range(21)]
        self.line(*top)
        self.line(*bot)
        if open_:
            self.d.ellipse(p([(x - 24, y - 24), (x + 24, y + 24)]), fill=INK)
            self.d.ellipse(p([(x - 10, y - 10), (x + 10, y + 10)]), fill=BLUE)

    def save(self, folder, name):
        self.im.resize((W, H), Image.LANCZOS).save(
            os.path.join(folder, name + '.png'), optimize=True)


def stand(c, arms, legs=((215, 290), (265, 290)), hip=(240, 200),
          neck=(240, 110), head=(240, 78)):
    c.head(*head)
    c.line(neck, hip)
    for a in arms:
        c.line(*a)
    for f in legs:
        c.line(hip, f)



def distance(c):
    c.eye(110, 160)
    for i in range(5):
        c.line((195 + 30 * i, 160), (210 + 30 * i, 160), colour=MOVE, width=8)
    c.line((340, 230), (380, 120), (420, 230))
    c.line((375, 230), (405, 170), (435, 230))
    c.line((320, 230), (445, 230))


def eye_roll(c):
    c.eye(240, 160, w=90)
    c.arc(240, 160, 110, -200, 120)



def blink(c):
    lid = [(140 - 70 + 140 * i / 20, 150 + 30 * math.sin(math.pi * i / 20))
           for i in range(21)]
    c.line(*lid)
    for dx in (-40, 0, 40):
        c.line((140 + dx, 180 - abs(dx) * 0.25), (140 + dx * 1.3, 205))
    c.eye(340, 160, w=70)
    c.arrow((215, 100), (265, 100))





def hand(c, x, y, tilt=0):
    c.d.rounded_rectangle(p([(x - 28, y - 10), (x + 28, y + 50)]), 14 * S,
                          fill=INK)
    for i, dx in enumerate((-21, -7, 7, 21)):
        c.line((x + dx, y - 6), (x + dx + tilt, y - 44 + abs(i - 1.5) * 6),
               width=10)
    c.line((x - 26, y + 20), (x - 48, y - 2), width=10)



def shake(c):
    for x in (160, 320):
        hand(c, x, 150)
        c.line((x, 200), (x, 290))
        for side in (-1, 1):
            for dy in (-20, 10, 40):
                c.line((x + side * 62, 150 + dy), (x + side * 80, 140 + dy),
                       colour=MOVE, width=8)


def wrist_circles(c):
    c.line((90, 250), (250, 170))
    c.d.ellipse(p([(240, 130), (310, 200)]), fill=INK)
    c.arc(275, 165, 75, -60, 250)


def wrist_stretch(c):
    stand(c, [((240, 125), (390, 125)), ((240, 135), (330, 160), (400, 105))])
    c.line((390, 125), (405, 75))
    c.arc(390, 125, 60, -10, -70)


def shrug(c):
    stand(c, [((240, 112), (195, 100), (175, 200)),
              ((240, 112), (285, 100), (305, 200))])
    c.arrow((160, 110), (160, 60))
    c.arrow((320, 110), (320, 60))


def neck_tilt(c):
    stand(c, [((240, 125), (195, 200)), ((240, 125), (285, 200))],
          head=(215, 82))
    c.arc(240, 110, 85, -150, -40)



def shoulder_roll(c):
    stand(c, [((240, 122), (205, 125), (195, 205)),
              ((240, 122), (275, 125), (285, 205))])
    c.arc(175, 100, 26, 0, 300)
    c.arc(305, 100, 26, 180, -120)



def reach_up(c):
    stand(c, [((240, 145), (170, 30)), ((240, 145), (310, 30))])
    c.arrow((120, 150), (120, 50))
    c.arrow((360, 150), (360, 50))



def side_bend(c):
    stand(c, [((222, 125), (262, 55), (190, 22)), ((222, 125), (178, 195))],
          neck=(218, 113), head=(203, 84))
    c.arc(240, 200, 170, -80, -130)



def back_bend(c):
    c.head(212, 80)
    c.line((226, 110), (250, 200))
    c.line((230, 125), (205, 165), (243, 190))
    c.line((250, 200), (255, 290))
    c.line((250, 200), (275, 290))
    c.arc(250, 200, 150, -70, -115)



def chest_open(c):
    c.head(262, 80)
    c.line((256, 110), (245, 200))
    c.line((254, 125), (215, 175), (192, 210))
    c.d.ellipse(p([(176, 196), (204, 224)]), fill=INK)
    c.line((245, 200), (235, 290))
    c.line((245, 200), (262, 290))
    c.arrow((295, 145), (355, 145))
    c.arc(254, 125, 120, 150, 120)


def walk(c):
    c.head(230, 78)
    c.line((232, 110), (245, 200))
    c.line((235, 125), (200, 165), (205, 205))
    c.line((235, 125), (275, 160), (300, 140))
    c.line((245, 200), (205, 245), (180, 290))
    c.line((245, 200), (270, 245), (300, 285))
    c.arrow((340, 260), (420, 260))


# The picture of any exercise the user adds: a figure ready to go, with a
# star for an exercise of their own.

def custom(c):
    stand(c, [((240, 125), (175, 95), (130, 60)),
              ((240, 125), (305, 95), (350, 60))])
    star = [(380 + (34 if i % 2 == 0 else 14)
             * math.cos(math.radians(-90 + 36 * i)),
             120 + (34 if i % 2 == 0 else 14)
             * math.sin(math.radians(-90 + 36 * i))) for i in range(10)]
    c.d.polygon(p(star), fill=MOVE)


PICTURES = {
    'custom': custom,
    'distance': distance, 'eye_roll': eye_roll, 'blink': blink,
    'shake': shake, 'wrist_circles': wrist_circles,
    'wrist_stretch': wrist_stretch, 'shrug': shrug, 'neck_tilt': neck_tilt,
    'shoulder_roll': shoulder_roll, 'reach_up': reach_up,
    'side_bend': side_bend, 'back_bend': back_bend,
    'chest_open': chest_open, 'walk': walk,
}

os.makedirs(sys.argv[1], exist_ok=True)
for name, draw in PICTURES.items():
    pic = Pic()
    draw(pic)
    pic.save(sys.argv[1], name)
