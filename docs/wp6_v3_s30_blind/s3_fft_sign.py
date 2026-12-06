"""Numerical check of the large-J sign step (l.5978-5985).
h = tau_S / v, tau_S = v^2 u', u = psi (1 + cos(lambda r))/lambda, lambda = J pi / D, v = 1 - r.
delta h = F h' - F h / v.  Claim: <h,|d|(F h')> bounded in J, total <h,|d| delta h> = -(lambda/2) int F v psi^2 + O(1).
Also the half-range (Neumann cos / sin) versions sum_n w_n (h,c_n)(dh,c_n), sum_n w_n (h,s_n)(dh,s_n),
which is the structure n*(position on sines, momentum on cosines) of the one-loop sum."""
import numpy as np

eps = 0.1
D = (1 - eps) / 2
delta = 0.1                   # 0 < delta < D/4 = 0.1125
a_, b_ = delta / 4, delta / 2


def psi(r):
    out = np.zeros_like(r)
    m = (r > a_) & (r < b_)
    out[m] = np.exp(-1.0 / ((r[m] - a_) * (b_ - r[m])) * 1e-4 * 4)
    return out


def F(r):
    r = np.clip(r, 1e-300, None)
    return -r - (1 - r) * np.log1p(-r) - r * np.log(eps)


# full-line FFT on a periodic box
L = 2.0
Ng = 2**17
xg = (np.arange(Ng) - Ng // 4) * (L / Ng)        # covers [-0.5, 1.5)
dx = L / Ng
k = 2 * np.pi * np.fft.fftfreq(Ng, d=dx)


def absd(f):
    return np.real(np.fft.ifft(np.abs(k) * np.fft.fft(f)))


def d(f):
    return np.real(np.fft.ifft(1j * k * np.fft.fft(f)))


# half-range bases on [0, D]
rg = np.linspace(0, D, 20001)
dr = rg[1] - rg[0]
wts = np.full_like(rg, dr); wts[0] = wts[-1] = dr / 2


def half_range_sums(hh, dhh, nmax):
    cs = 0.0; ss = 0.0
    for n0 in range(0, nmax + 1, 400):
        ns = np.arange(max(n0, 1), min(n0 + 400, nmax + 1))
        if len(ns) == 0:
            continue
        wn = np.pi * ns / D
        C = np.sqrt(2 / D) * np.cos(np.outer(wn, rg))
        S = np.sqrt(2 / D) * np.sin(np.outer(wn, rg))
        cs += np.sum(wn * (C @ (wts * hh)) * (C @ (wts * dhh)))
        ss += np.sum(wn * (S @ (wts * hh)) * (S @ (wts * dhh)))
    return cs, ss


print(f'{"J":>5} {"lam":>8} {"<h,|d|Fh_prime>":>16} {"-<h,|d|Fh/v>":>14} {"total":>12} {"pred":>12} {"tot/pred":>9} {"cos-sum/pred":>12} {"sin-sum/pred":>12}')
for J in [10, 20, 40, 80, 160, 320, 640, 1280]:
    lam = J * np.pi / D
    r = xg
    vfun = 1 - r
    ps = psi(r)
    u = ps * (1 + np.cos(lam * r)) / lam
    up = d(u)
    tau = vfun**2 * up  # tau_S = v^2 u-prime
    h = vfun * up       # = tau_S / v (avoids 0/0 at r=1, where psi=0)
    hp = d(h)
    Fr = np.where((r > 0) & (r < 1 - eps), F(np.clip(r, 1e-12, 1 - eps)), 0.0)
    term1 = np.sum(h * absd(Fr * hp)) * dx
    term2 = -np.sum(h * absd(Fr * up)) * dx   # F h / v = F u-prime
    total = term1 + term2
    pred = -(lam / 2) * np.sum(Fr * vfun * ps**2) * dx
    # half-range
    vr = 1 - rg
    psr = np.interp(rg, xg, ps)
    hr = np.interp(rg, xg, h)
    hpr = np.interp(rg, xg, hp)
    Frr = F(np.clip(rg, 1e-12, None))
    dhr = Frr * hpr - Frr * hr / vr
    cs, ss = half_range_sums(hr, dhr, nmax=int(6 * J) + 400) if J <= 160 else (np.nan, np.nan)
    print(f'{J:5d} {lam:8.1f} {term1:16.5e} {term2:14.5e} {total:12.5e} {pred:12.5e} {total/pred:9.4f} {cs/pred:12.4f} {ss/pred:12.4f}')
