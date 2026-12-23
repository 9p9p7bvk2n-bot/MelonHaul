"""Все звуки синтезированы здесь, чужих записей нет."""
import math, random, struct, wave, os
R = 22050
out = os.path.join(os.path.dirname(__file__), '..', 'audio')
random.seed(3)
def save(name, s):
    peak = max(abs(x) for x in s)
    with wave.open(os.path.join(out, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes(b''.join(struct.pack('<h', int(x / peak * 26000)) for x in s))
T = 2 * math.pi
# Целое число периодов за 1 с — петля без щелчка.
save('engine', [sum(math.sin(T * 55 * k * i / R + k) / k for k in (1, 2, 3, 4, 6)) * (1 + .35 * math.sin(T * 27 * i / R)) for i in range(R)])
lp, sp = 0, []
for i in range(int(R * .28)):
    t = i / R; lp += .25 * (random.uniform(-1, 1) - lp)
    sp.append((lp * 1.6 + .6 * math.sin(T * (170 - 330 * t) * t)) * math.exp(-t * 17))
save('splat', sp)
def tune(notes, d):
    s = [0.0] * int(R * (len(notes) * d + .6))
    for n, f in enumerate(notes):
        for i in range(int(R * .55)):
            t = i / R; s[int(n * d * R) + i] += (math.sin(T * f * t) + .3 * math.sin(T * 2 * f * t)) * math.exp(-t * 6) * min(1, t * 200)
    return s
save('win', tune([523, 659, 784, 1047], .12)); save('fail', tune([392, 330, 262], .2))
# Топот копыт: два удара за цикл, ровно 1 с, поэтому петля без щелчка.
h = [0.0] * R
for at, vol in ((0, 1), (.14, .7), (.27, .85), (.5, 1), (.64, .7), (.77, .85)):
    lp = 0
    for i in range(int(R * .12)):
        t = i / R; lp += .35 * (random.uniform(-1, 1) - lp)
        h[(int(at * R) + i) % R] += vol * (math.sin(T * (95 + 90 * math.exp(-t * 60)) * t) + lp * .8) * math.exp(-t * 38) * min(1, t * 900)
save('hooves', h)
# Лязг доспехов.
save('clank', [sum(math.sin(T * f * i / R) * math.exp(-i / R * d) for f, d in ((620, 14), (1130, 17), (1870, 22), (2710, 28), (3490, 34))) * min(1, i / 60) for i in range(int(R * .4))])
