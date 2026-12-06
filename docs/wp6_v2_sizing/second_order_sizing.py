# Sizing only (one mode pair, position data only): is the second-order correction of (A.44) elementary?
# Z^1 at second order solves f_TT - f_xx = T * (d_r Z2)(d_l Z2) with f = T*Z^(2), zero data on T = eps (Duhamel).
import sympy as sp, time
Tp, xi, T, x, rho = sp.symbols('Tp xi T x rho', real=True)
eps = sp.Rational(1, 4); a = 1 - eps; D = a/2
n, m = 2, 3                                  # one concrete mode pair (generic, n != m)
wn, wm = n*sp.pi/D, m*sp.pi/D
def first_order(w):                          # first-order f for Q = cos(w rho), P = 0 (verified formula, linear_map_check.py)
    rh = lambda s: (s + a)/2
    up, lo = rh(x + (T - eps)), rh(x - (T - eps))
    return sp.Rational(1, 2)*eps*(sp.cos(w*up) + sp.cos(w*lo)) + sp.integrate(sp.cos(w*rho), (rho, lo, up))
t0 = time.time()
Zn, Zm = first_order(wn)/T, first_order(wm)/T
# d_r = d_x - d_T, d_l = -d_x - d_T  (T = 1 - r - l, x = r - l)
dr = lambda F: sp.diff(F, x) - sp.diff(F, T)
dl = lambda F: -sp.diff(F, x) - sp.diff(F, T)
src = sp.expand(T*dr(Zn)*dl(Zm))
print('source T*S: terms =', len(sp.Add.make_args(src)), ' (contains 1/T factors:', src.has(1/T), ')')
inner = sp.integrate(src.subs({T: Tp, x: xi}), (xi, x - (T - Tp), x + (T - Tp)))
inner = sp.expand(inner)
print('after xi-integral: terms =', len(sp.Add.make_args(inner)), f'({time.time()-t0:.1f} s)')
# Try the T'-integral of one representative term only, to see which special functions appear.
term = [t for t in sp.Add.make_args(inner) if t.has(1/Tp)][0]
res = sp.integrate(term, (Tp, eps, T))
print('one 1/Tp term integrates to special functions:', sorted({type(f).__name__ for f in res.atoms(sp.Function)}),
      f'({time.time()-t0:.1f} s)')
