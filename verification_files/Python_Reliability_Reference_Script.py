#!/usr/bin/env python3
"""
Python_Reliability_Reference_Script.py
40-digit reference values for the RBD library hand-calc cases HC01-HC20.

This script works every Verification case from its inputs in mpmath, independent of Excel and of the SysML
model. Each case below lists its inputs, then its formula, then records the answer.
The comparisons themselves live in the hand-calc workbook.

How to Run:
* Assumes an existing python installation
python -m pip install mpmath
python Python_Reliability_Reference_Script.py

Writes reference_values.txt, the table printed on screen with the run date and versions,
in the same folder as this script.
"""

import datetime
import platform
from pathlib import Path

import mpmath as mp


# --- Settings
# mpmath carries 80 significant digits through every step and 40 are reported, so rounding
# inside a calculation can never reach the digits that get written out.
mp.mp.dps = 80
DIGITS = 40 # digits printed for each answer


# --- Helpers used by the cases
def exact(text):
    """An input value, typed as text so it's taken exactly as written.
    A plain Python number like 2e-5 would first be rounded to binary, and that rounding
    would end up in the answer."""
    return mp.mpf(text)


def one_minus_exp_of_negative(x):
    """1 - e^(-x): the failure probability for an exponent x (lambda t, or (t/eta)^beta).

    When x is small, e^(-x) is very close to 1, for example 0.999998500001125 at x = 1.5e-6,
    and the answer is the small part at the end. Subtracting from 1 throws away the digits the
    leading 9s used up. In a 16-digit double that leaves HC03 about 1.3 ppt off, and at
    x = 3.4e-18 e^(-x) rounds to exactly 1, so the answer is 0.

    expm1(y) works out e^y - 1 directly, so -expm1(-x) = 1 - e^(-x) keeps every digit.
    At 80 digits the plain form gives the same 40 digits here, so this is a safeguard.
    The library's OneMinusExpOfNegative calc does the same job with a series."""
    return -mp.expm1(-x)


def binomial_sum(n, q, working):
    """Sum of C(n,j) (1-q)^j q^(n-j) over the listed counts j of working members.
    n is the number of identical members, and q is one member's failure probability.
    Each term is the probability that exactly j members work and the other n - j have failed."""
    return mp.fsum(mp.binomial(n, j) * (1 - q) ** j * q ** (n - j) for j in working)


# --- The cases
# Every input below is made up for testing. None of it is component or TRAS data.
# Most are round numbers so the answer is easy to check by hand. The few picked for
# another reason have a note saying why.
# They match the Verification cases in the model and the workbook.
# results holds one row per case: ID, calc under test, answer.
results = []

# HC01 ExponentialReliability: R = e^(-lambda t)
lam = exact('2e-5') # failure rate, per hour
t = exact('1000') # exposure time, hours
R = mp.exp(-lam * t)
results.append(('HC01', 'ExponentialReliability', R))

# HC02 ExponentialFailureProbability: Pf = 1 - e^(-lambda t)
# lambda t = 0.02 is above the model's 1e-3 switch, so this one runs its plain formula.
lam = exact('2e-5') # failure rate, per hour (same block as HC01)
t = exact('1000') # exposure time, hours
Pf = one_minus_exp_of_negative(lam * t)
results.append(('HC02', 'ExponentialFailureProbability', Pf))

# HC03 ExponentialFailureProbability at small lambda t
# Picked small: lambda t = 1.5e-6 sends the model down its series branch.
lam = exact('1e-6') # failure rate, per hour
t = exact('1.5') # exposure time, hours (one flight)
Pf = one_minus_exp_of_negative(lam * t)
results.append(('HC03', 'ExponentialFailureProbability', Pf))

# HC04 MTBFFromRate: MTBF = 1 / lambda
lam = exact('2e-5') # failure rate, per hour
MTBF = 1 / lam
results.append(('HC04', 'MTBFFromRate', MTBF))

# HC05 SteadyStateAvailability: A = MTBF / (MTBF + MTTR)
MTBF = exact('1000') # mean time between failures, hours
MTTR = exact('10') # mean time to repair, hours
A = MTBF / (MTBF + MTTR)
results.append(('HC05', 'SteadyStateAvailability', A))

# HC06 ProbabilityPerHour: Pf per hour = Pf / t
# Pf picked so the answer comes out to exactly 1e-6 per hour.
Pf = exact('1.5e-6') # failure probability over the exposure
t = exact('1.5') # exposure time, hours
Pf_per_hour = Pf / t # average over the exposure, as AC 25.1309 defines it
results.append(('HC06', 'ProbabilityPerHour', Pf_per_hour))

# HC07 OneMinusExpOfNegative: 1 - e^(-x)
# x sits just under the model's 1e-3 switch, where its series leaves the most out.
x = exact('9.99e-4') # just under the model's 1e-3 switch to its series
results.append(('HC07', 'OneMinusExpOfNegative', one_minus_exp_of_negative(x)))

# HC08 WeibullReliability: R = e^(-(t/eta)^beta)
t = exact('1000') # exposure time, hours
eta = exact('1e4') # Weibull scale, hours
beta = exact('1.5') # Weibull shape, no units
R = mp.exp(-(t / eta) ** beta)
results.append(('HC08', 'WeibullReliability', R))

# HC09 WeibullFailureProbability: Pf = 1 - e^(-(t/eta)^beta)
# Picked so (t/eta)^beta = 3.375e-18. At that size 1 - e^(-x) in a double comes out 0.
t = exact('1.5') # exposure time, hours
eta = exact('1e6') # Weibull scale, hours
beta = exact('3') # Weibull shape, no units (wear-out)
Pf = one_minus_exp_of_negative((t / eta) ** beta)
results.append(('HC09', 'WeibullFailureProbability', Pf))

# HC10 WeibullMeanLife: mean life = eta x Gamma(1 + 1/beta)
# beta = 2 makes the exact answer 500 x sqrt(pi), a closed form to check against.
eta = exact('1000') # Weibull scale, hours
beta = exact('2') # Weibull shape, no units
mean_life = eta * mp.gamma(1 + 1 / beta)
results.append(('HC10', 'WeibullMeanLife', mean_life))

# HC11 SeriesReliability: R = R1 x R2 x R3
R1, R2, R3 = exact('0.99'), exact('0.98'), exact('0.97') # member reliabilities
R = R1 * R2 * R3
results.append(('HC11', 'SeriesReliability', R))

# HC12 SeriesFailureProbability: Pf = 1 - (1-q1)(1-q2)(1-q3)
q1, q2, q3 = exact('0.001'), exact('0.002'), exact('0.003') # member failure probabilities
Pf = 1 - (1 - q1) * (1 - q2) * (1 - q3)
results.append(('HC12', 'SeriesFailureProbability', Pf))

# HC13 ParallelReliability: R = 1 - (1-R1)(1-R2)(1-R3)
R1, R2, R3 = exact('0.9'), exact('0.8'), exact('0.7') # member reliabilities
R = 1 - (1 - R1) * (1 - R2) * (1 - R3)
results.append(('HC13', 'ParallelReliability', R))

# HC14 ParallelFailureProbability: Pf = q1 x q2 x q3
q1, q2, q3 = exact('0.001'), exact('0.002'), exact('0.003') # member failure probabilities
Pf = q1 * q2 * q3
results.append(('HC14', 'ParallelFailureProbability', Pf))

# HC15 KOutOfNReliability: works if at least k of n members work
k = 2 # members that have to work
n = 3 # members in the group
q = exact('0.01') # failure probability of one member
R = binomial_sum(n, q, working=range(k, n + 1)) # j = k to n working (range stops before n + 1)
results.append(('HC15', 'KOutOfNReliability', R))

# HC16 KOutOfNFailureProbability: fails if fewer than k of n work
# q = 1e-6 makes Pf about 3q^2 = 3e-12, to test the small end.
k = 2 # members that have to work
n = 3 # members in the group
q = exact('1e-6') # failure probability of one member
Pf = binomial_sum(n, q, working=range(0, k)) # j = 0 to k - 1 working
results.append(('HC16', 'KOutOfNFailureProbability', Pf))

# HC17 KOutOfNStructure: 2-of-3 group of identical exponential units
lam = exact('1e-4') # failure rate of each unit, per hour
t = exact('100') # exposure time, hours
k = 2 # units that have to work
n = 3 # units in the group
q = one_minus_exp_of_negative(lam * t) # one unit's failure probability
Pf = binomial_sum(n, q, working=range(0, k)) # j = 0 to k - 1 working
results.append(('HC17', 'KOutOfNStructure', Pf))

# HC18 Nested structure: two sleeves in series, three locks in parallel in each
# Same shape as the TRAS stay-stowed RBD, but lambda and t are made up.
lam = exact('1e-6') # failure rate of each lock, per hour
t = exact('500') # exposure time (check interval), hours
locks_per_sleeve = 3
sleeves = 2
q_lock = one_minus_exp_of_negative(lam * t) # one lock fails
q_sleeve = q_lock ** locks_per_sleeve # parallel: a sleeve fails only if all its locks fail
Pf = 1 - (1 - q_sleeve) ** sleeves # series: the pair fails if either sleeve fails
results.append(('HC18', 'SeriesStructure, ParallelStructure', Pf))

# HC19 Exposure time read up two levels of structure
t = exact('500') # the locks' exposure time, hours
results.append(('HC19', 'ReliabilityStructure (exposureTime)', t))
# There's no math here. Only the MSOSA run tests that the value reaches the top.

# HC20 RestorableSeries: A = A1 x A2
lam1 = exact('1e-3') # block 1 failure rate, per hour
MTTR1 = exact('10') # block 1 mean time to repair, hours
lam2 = exact('2e-3') # block 2 failure rate, per hour
MTTR2 = exact('5') # block 2 mean time to repair, hours
MTBF1 = 1 / lam1
MTBF2 = 1 / lam2
A1 = MTBF1 / (MTBF1 + MTTR1)
A2 = MTBF2 / (MTBF2 + MTTR2)
results.append(('HC20', 'RestorableSeries', A1 * A2))


# --- Output
stamp = datetime.datetime.now().strftime('%Y-%m-%d %H:%M')
here = Path(__file__).resolve().parent # outputs go next to this script, wherever it's run from

# Screen and reference_values.txt: each answer at 40 digits, plus the nearest double,
# which is what Excel and MSOSA actually hold.
lines = [f'Run {stamp}, Python {platform.python_version()}, mpmath {mp.__version__}, '
         f'{mp.mp.dps}-digit working precision', '',
         f"{'ID':5} {'Under test':37} {'Reference (40 digits)':52} Nearest double"]
for case_id, under_test, answer in results:
    lines.append(f'{case_id:5} {under_test:37} {mp.nstr(answer, DIGITS):52} {float(answer)!r}')
text = '\n'.join(lines) + '\n'
print(text)
(here / 'reference_values.txt').write_text(text, encoding='utf-8')
print(f'Wrote reference_values.txt in {here}')