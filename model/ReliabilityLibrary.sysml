library package ReliabilityLibrary {
    doc /* Reliability block diagram (RBD) library for SysML v2. Import this package to get every public type, calc, block, requirement, and analysis below. */
    comment 'How the notes are organized:'
    /* Every package and def has a doc that says what it is and why it's here.
     * Longer notes are named comments, so a view can leave them out with one filter line.
     * 'Why ...' is a design decision. 'Math' works the formula through. 'Syntax' explains a SysML v2 form.
     * 'Check' gives a hand number and the Verification case that tests it. 'Scope' says what a def doesn't cover.
     * 'Sources' says where something came from.
     * This view filter keeps docs and drops the named comments:
     * filter not (istype KerML::Root::Comment) or (istype KerML::Root::Documentation); */
    comment 'Why one import?'
    /* These are public imports, so one line, private import ReliabilityLibrary::*;, gives a model everything below.
     * Each package only uses the ones before it in this list, so a change can't break anything earlier in the chain:
     * ReliabilityQuantities -> ReliabilityMetadata -> FundamentalCalculations -> AggregateCalculations -> BlocksAndStructures
     * -> ReliabilityRequirements -> Analyses. */
    comment Sources
    /* SysML v2 syntax references used while building the library:
     * https://sensmetry.com/sysml-cheatsheet/
     * https://sensmetry.com/advent-of-sysml-v2-lesson-16-value-rollups-and-advanced-calculations/
     * https://docs.nomagic.com/SYSML2EP/2026x-refresh1/invoking-calculations-304014905.html */
    public import ReliabilityQuantities::*;
    public import ReliabilityMetadata::*;
    public import FundamentalCalculations::*;
    public import AggregateCalculations::*;
    public import BlocksAndStructures::*;
    public import ReliabilityRequirements::*;
    public import Analyses::*;
    package ReliabilityQuantities {
        doc /* The number types the library computes with. Each is a Real, and its unit is fixed by convention and stated in its doc. Write whole numbers with a decimal point (500.0, not 500), because MSOSA keeps a bare 500 as an Integer and ToString (which we need to maintain precision) then rejects it. */
        private import ScalarValues::*;
        comment 'Why plain Reals?'
        /* MSOSA 2026x Refresh1 doesn't convert units, even when asked. In my tests, arithmetic and comparisons between seconds and
         * hours used the bare numbers, so the same time in two units didn't come out equal. ConvertQuantity came back unevaluated,
         * since the standard library declares it without a formula. A calc with t typed as an ISQ duration took a time in seconds
         * as that many hours and gave the wrong R, and Validate didn't flag seconds and hours being mixed.
         * So ISQ types would look unit-checked when they aren't. Plain Reals don't check units either, and each type's doc states
         * its unit: hours for times and per hour for rates.
         * Don't put units on values going into the library. Its calcs also take a time in seconds as that many hours, and Validate
         * doesn't flag that either.
         * Once the evaluator converts units, these can be retyped on the ISQ library (DurationValue for the times, and so on). */
        attribute def FailureRateValue :> Real {
            doc /* Constant failure rate, λ, in failures per hour (1/h). */
        }
        attribute def RepairRateValue :> Real {
            doc /* Repair rate, μ, in repairs per hour (1/h). */
        }
        attribute def ExposureTimeValue :> Real {
            doc /* Hours an item is exposed to failure: mission time, one flight cycle, or the time between checks. */
        }
        attribute def MTBFValue :> Real {
            doc /* Mean time between failures, in hours. Also used for a non-repaired item's mean life. */
        }
        attribute def MTTRValue :> Real {
            doc /* Mean time to repair, in hours. */
        }
        attribute def ProbabilityValue :> Real {
            doc /* A probability, 0 to 1: reliability, failure probability, or availability. */
        }
        attribute def FailureModeRatioValue :> Real {
            doc /* Failure mode ratio α (MIL-STD-1629A): the share of a part's λ that is one failure mode, 0 to 1. */
            comment 'Why does it exist?'
            /* Different functions care about different modes. A lock can fail to hold or fail to release, and an RBD for holding
             * needs only the fail-to-hold rate, which is α times the lock's total rate. */
        }
        attribute def ProbabilityPerHourValue :> Real {
            doc /* Average probability of failure per hour of exposure (1/h), the unit of a per-flight-hour budget like 1e-9. */
            comment 'Why its own type?'
            /* A per-hour probability isn't a probability, since it's per hour. Giving it its own type shows which of the two a calc or
             * a requirement expects. */
        }
        attribute def WeibullShapeValue :> Real {
            doc /* Weibull shape β, no units. β < 1 is early-life failure, β = 1 is a constant rate, and β > 1 is wear-out. */
        }
        attribute def WeibullScaleValue :> Real {
            doc /* Weibull scale η, also called the characteristic life, in hours: the age by which 63.2% of items have failed. */
        }
    }
    package ReliabilityMetadata {
        doc /* Tags for where a number came from, which standard the math follows, and what a result assumes. */
        private import ScalarValues::*;
        comment 'Why plain metadata?'
        /* DataOrigination goes on every λ and MTTR, StandardTrace on each calc def that follows a standard's formula, and Assumption wherever a result depends on
         * something the model can't check. These are plain metadata, the v2 replacement for v1 stereotypes with tagged values.
         * They carry values and show in the metadata compartment.
         * Semantic metadata is the other kind. It makes the element a specialization of a base type and shows as <<#keyword>> in
         * place of the element's own keyword. None of these three say what an element is, so none of them are semantic. */
        enum def MilHdbk217FEnvironment {
            doc /* MIL-HDBK-217F application environments, section 3. Pick the one the part actually lives in. In 217F it drives the environment factor on λ. Nothing in this library applies that factor. */
            GB {
                doc /* Ground, benign */
            }
            GF {
                doc /* Ground, fixed */
            }
            GM {
                doc /* Ground, mobile */
            }
            NS {
                doc /* Naval, sheltered */
            }
            NU {
                doc /* Naval, unsheltered */
            }
            AIC {
                doc /* Airborne, inhabited, cargo */
            }
            AIF {
                doc /* Airborne, inhabited, fighter */
            }
            AUC {
                doc /* Airborne, uninhabited, cargo */
            }
            AUF {
                doc /* Airborne, uninhabited, fighter */
            }
            ARW {
                doc /* Airborne, rotary wing */
            }
            SF {
                doc /* Space, flight */
            }
            MF {
                doc /* Missile, flight */
            }
            ML {
                doc /* Missile, launch */
            }
            CL {
                doc /* Cannon, launch */
            }
        }
        enum def DataBasis {
            doc /* How a number was obtained: published, computed, or allocated. */
            published {
                doc /* Taken from a public source: a datasheet, a handbook table, or a paper. The note says so when the printed number was converted, for example an MTBF turned into a rate. */
            }
            computed {
                doc /* Worked out with a handbook procedure, for example a 217F parts count. */
            }
            allocated {
                doc /* Engineering allocation: a value I assigned, with no published source behind it. */
            }
        }
        metadata def DataOrigination {
            doc /* Where a number came from. Enough that someone can open the source and find the same value. */
            attribute source : String;
            attribute section : String;
            attribute environment : MilHdbk217FEnvironment;
            attribute basis : DataBasis;
            attribute qualityFactor : Real [0..1];
            attribute note : String [0..1];
        }
        metadata def StandardTrace {
            doc /* Which standard or handbook clause a calc implements. */
            attribute standardName : String;
            attribute clause : String;
            comment Syntax
            /* Writing @StandardTrace { ... } inside a calc def attaches the metadata to whatever it sits in, which is the calc.
             * So ExponentialReliability says in the model itself that it is MIL-HDBK-338B, 5.3.4 Exponential Distribution.
             * That's what shows in the metadata compartment in a view. A calc can carry more than one. */
        }
        metadata def Assumption {
            doc /* Something a result depends on that the model does not check, for example that lock layers fail independently. */
            attribute statement : String;
        }
    }
    package FundamentalCalculations {
        doc /* Math for one item: R, Pf, and mean life under a constant rate or a Weibull, plus availability and probability per hour. */
        private import ScalarValues::*;
        comment Syntax
        /* Plain SysML expressions, no script language, except WeibullMeanLife (see its notes). The MSOSA 2026x Refresh1 SysML v2
         * Evaluation plugin evaluates them as written.
         * Each calc puts its formula on the return line, return x : Type = ...;, because a separate x = ...; line doesn't evaluate in MSOSA.
         * MSOSA matches arguments by position, so pass them in the order the ins are declared.
         * A calc always has a result parameter, and only one declared with return counts as the calc's own. An out that redefines
         * result is just an out. A calc def is a reusable formula. Nothing runs until something calls it, for example
         * ExponentialReliability(failureModeRate, exposureTime) inside a block. */
        comment 'Why is Pf carried next to R?'
        /* The two numbers I carry for everything: R, the probability an item works through its whole exposure time, and Pf
         * (q in the formulas), the probability it fails during that time. On paper R + Pf = 1.
         * But once Pf gets tiny, working it out as 1 - R stops being accurate. A double holds about 16 digits, so near R = 1 the
         * subtraction loses Pf's digits, and below about 5.6e-17 it gives exactly 0. So I calculate the two separately, each from
         * the small end. The structures build their Pf from the members' Pf and never get it as 1 - R. */
        comment 'Why does Pf go through OneMinusExpOfNegative?'
        /* Both life models end in the same two formulas, R = e^(-x) and Pf = 1 - e^(-x). For a constant rate x = λt, and for a new
         * Weibull item x = (t/η)^β. R near 1 is fine to compute directly. Pf goes through OneMinusExpOfNegative, so the small-number fix
         * is written once and both life models use it. */
        private attribute e : Real = 2.718281828459045 {
            doc /* Euler's number, to double precision. */
            comment 'Why a constant?'
            /* The SysML function library has no exp(), so e^(-x) is this constant raised to a power with ^.
             * Not called eulerNumber because ISQ already has an eulerNumber (a fluid-flow ratio). Private so it can't clash with anyone else's e. */
        }
        calc def OneMinusExpOfNegative {
            doc /* 1 - e^(-x), kept accurate when x is tiny. Every single-item Pf goes through this. */
            in x : Real;
            /* [LLM-SYNTAX] return expression */
            return result : Real = if x < 0.001 ? x * (1 - x / 2 * (1 - x / 3 * (1 - x / 4 * (1 - x / 5)))) else 1 - e ^ -x;
            comment 'Why does it exist?'
            /* 1 - e^(-x) subtracts two numbers that are both nearly 1, so it loses accuracy as x gets small. It's off by 1.29 ppt at
             * x = 1.5e-6, and it's exactly 0 once x drops below about 5.6e-17. A wear-out item over one flight can land near 1e-18,
             * so the plain formula would say it can't fail.
             * Below x = 1e-3 this uses the Taylor series instead, where the leading 1 cancels on paper before anything is computed.
             * Above it the plain formula is good to better than 0.1 ppt. A sweep from x = 1e-20 to 1 against 40-digit values stayed
             * under 0.06 ppt. */
            comment Math
            /* 1 - e^(-x) = x - x^2/2 + x^3/6 - x^4/24 + x^5/120 - ...
             * Written nested as x(1 - x/2(1 - x/3(1 - x/4(1 - x/5)))), so each step multiplies instead of raising a power.
             * At the switch point the first left-out term is under 2e-18 of the answer. */
            comment Syntax /* if c ? a else b is SysML's if-then-else expression. Only the branch that's picked gets evaluated. */
            comment Check
            /* x = 9.99e-4 tests the series just under the switch point, where the left-out terms are largest (HC07).
             * The plain branch runs in HC02, and tiny x in HC03 and HC09. */
        }
        calc def ExponentialReliability {
            doc /* Probability one item survives its exposure time at a constant failure rate: R = e^(-λt). */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.3.4 Exponential Distribution";
            }
            in lambda : FailureRateValue;
            in t : ExposureTimeValue;
            return reliability : ProbabilityValue = e ^ (-lambda * t);
            comment Math
            /* λ is per hour and t is in hours, so λt has no units.
             * Constant rates are what MIL-HDBK-217F gives, so this is the model that data assumes.
             * ExponentialBlock calls this with its failureModeRate (λ times the failure mode ratio) and its exposure time. */
            comment Check /* λ = 2e-5 /h over 1000 h gives e^(-0.02) = 0.980198673306755 (HC01). */
        }
        calc def ExponentialFailureProbability {
            doc /* Probability one item fails within its exposure time at a constant failure rate: Pf = 1 - e^(-λt). */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.3.4 Exponential Distribution";
            }
            in lambda : FailureRateValue;
            in t : ExposureTimeValue;
            return failureProbability : ProbabilityValue = OneMinusExpOfNegative(lambda * t);
            comment Math /* Same exponent as ExponentialReliability, through OneMinusExpOfNegative so small λt keeps its digits. For small λt, Pf is about λt. */
            comment Check
            /* λ = 2e-5 /h over 1000 h gives 0.0198013266932447 (HC02).
             * λ = 1e-6 /h over a 1.5 h flight gives 1.49999887500056e-6, which goes through the series branch (HC03). */
        }
        calc def MTBFFromRate {
            doc /* MTBF = 1/λ, in hours. Only holds for a constant rate: one block, or blocks in series. */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.3.4 Exponential Distribution";
            }
            in lambda : FailureRateValue;
            return mtbf : MTBFValue = 1 / lambda;
            comment 'Why basic MTBF?'
            /* With redundancy the time to failure isn't exponential any more, so 1/λ isn't the MTBF.
             * That's why every item in the library reports basic MTBF: 1 over the sum of every λ in it, as if everything were in series.
             * It's the maintenance-demand number, since any failure pulls a part whether or not redundancy covers it. */
            comment Check /* λ = 2e-5 /h gives 50,000 h (HC04). */
        }
        calc def SteadyStateAvailability {
            doc /* Inherent availability of a repaired item: A = MTBF / (MTBF + MTTR). */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.7.1 Basic Concepts (Availability Theory)";
            }
            in mtbf : MTBFValue;
            in mttr : MTTRValue;
            return availability : ProbabilityValue = mtbf / (mtbf + mttr);
            comment Math
            /* The long-run fraction of time a repaired item is up. Only active repair time counts, not waiting for parts or a crew.
             * RestorableBlock calls this with its basic MTBF. */
            comment Scope /* Shared repair crews, spares, and standby need Markov models, which this library doesn't do. */
            comment Check /* MTBF 1000 h and MTTR 10 h give 0.990099009900990 (HC05). */
        }
        calc def ProbabilityPerHour {
            doc /* Average failure probability per hour of exposure: Pf over the exposure divided by its length. */
            @Assumption { statement = "Comparable with a per-flight-hour budget only when t is one flight of mean duration."; }
            in q : ProbabilityValue;
            in t : ExposureTimeValue;
            return probabilityPerHour : ProbabilityPerHourValue = q / t;
            comment Math
            /* Average probability per flight hour as AC 25.1309-1B and AMC 25.1309 describe it: the probability over a flight of
             * mean duration, divided by that duration. It's what lets an RBD evaluated over a 1.5 h flight be compared with a
             * per-flight-hour budget like 1e-9. */
            comment Scope
            /* For a latent failure that stays hidden for a check interval, Pf over the interval divided by the interval is a
             * different number from the per-flight-hour value. The safety-assessment guidance treats latent failures per flight,
             * which this calc doesn't do. */
            comment Check /* Pf = 1.5e-6 over 1.5 h gives 1e-6 per hour (HC06). */
        }
        calc def WeibullReliability {
            doc /* Probability a new Weibull item survives its exposure time: R = e^(-((t/η)^β)). */
            @StandardTrace {
                standardName = "NIST/SEMATECH e-Handbook of Statistical Methods";
                clause = "8.1.6.2 Weibull";
            }
            in t : ExposureTimeValue;
            in eta : WeibullScaleValue;
            in beta : WeibullShapeValue;
            return reliability : ProbabilityValue = e ^ -((t / eta) ^ beta);
            comment Math /* Same form as ExponentialReliability with (t/η)^β in place of λt. β = 1 gives back the constant-rate block with η = 1/λ. */
            comment Syntax
            /* In SysML a leading minus binds tighter than ^, so -(t / eta) ^ beta would mean (-(t / eta)) ^ beta, a negative number
             * raised to a fractional power. The extra brackets keep the minus outside the power. MSOSA reads it this way, and so
             * does Excel. MATLAB and Python don't, so watch for it in hand checks. */
            comment Scope
            /* A new item only: the exposure starts at age 0. An item that has already run for a while has a higher Pf over the same
             * exposure when β > 1, and that needs the age as an input. */
            comment Check /* t = 1000 h, η = 10,000 h, β = 1.5: e^(-(0.1^1.5)) = 0.968871994340075 (HC08). */
        }
        calc def WeibullFailureProbability {
            doc /* Probability a new Weibull item fails during its exposure time: Pf = 1 - e^(-((t/η)^β)). */
            @StandardTrace {
                standardName = "NIST/SEMATECH e-Handbook of Statistical Methods";
                clause = "8.1.6.2 Weibull";
            }
            in t : ExposureTimeValue;
            in eta : WeibullScaleValue;
            in beta : WeibullShapeValue;
            return failureProbability : ProbabilityValue = OneMinusExpOfNegative((t / eta) ^ beta);
            comment Math
            /* Same as ExponentialFailureProbability with (t/η)^β in place of λt. A wear-out item over a short exposure has a tiny (t/η)^β,
             * which is why this goes through OneMinusExpOfNegative. */
            comment Check /* t = 1.5 h, η = 1e6 h, β = 3: (1.5e-6)^3 = 3.375e-18. The plain 1 - e^(-x) gives exactly 0 here (HC09). */
        }
        /* [LLM-SYNTAX] WeibullMeanLife */
        calc def WeibullMeanLife {
            doc /* Mean life of a Weibull item, ηΓ(1 + 1/β), in hours. The constant-rate version is MTBFFromRate. */
            @StandardTrace {
                standardName = "NIST/SEMATECH e-Handbook of Statistical Methods";
                clause = "8.1.6.2 Weibull";
            }
            in eta : WeibullScaleValue;
            in beta : WeibullShapeValue;
            return meanLife : MTBFValue;
            language "Python" /* import math; meanLife = eta * math.gamma(1.0 + 1.0 / beta) */
            comment 'Why Jython?'
            /* The mean needs the gamma function Γ, and the SysML function library doesn't have one. Jython's math module does.
             * The R and Pf calcs above don't need Γ, so they stay plain SysML, and this is the only calc that calls a script language. */
            comment Scope
            /* MSOSA runs the Python text. A SysML v2 tool without Jython won't evaluate this calc. The rest of the library doesn't
             * depend on it. */
            comment Syntax
            /* language "Python" runs the text between the comment marks in Jython. The ins arrive as variables with the same names,
             * and the script sets the answer by assigning to the return parameter, meanLife.
             * MSOSA shows a script that's spread over lines with a * at the start of each extra line, like any comment, and in my tests
             * a flat multi-line script still ran after the project was reopened. I haven't tested indented Python (an if or for
             * block), so I keep scripts flat. This one fits on one line.
             * 1.0 / beta, not 1 / beta, because Jython is Python 2.7. MSOSA hands the script each value as the type it was written in,
             * even for a Real input, so a whole number arrives as an int and int / int drops the fraction.
             * So write Reals with a decimal point (2.0, not 2) wherever they feed a script. */
            comment Check /* η = 1000 h, β = 2: 1000 x Γ(1.5) = 1000 x sqrt(π)/2 = 886.226925452758 h (HC10). */
        }
    }
    package AggregateCalculations {
        doc /* Rules for combining members into one number: series, parallel, and k-of-n. */
        private import ScalarValues::*;
        private import NumericalFunctions::*;
        private import ControlFunctions::*;
        comment Syntax
        /* What each import gives me. ScalarValues has Real and Integer. NumericalFunctions has sum() and product(), which add up
         * or multiply out every value in a list. ControlFunctions has collect and reduce, the two list operations I call with ->.
         * The name after -> has to be visible like any other name, so ControlFunctions gets imported even though I never type it.
         * The Dassault StandardFunctionsExamples sample does the same wherever it uses ->reduce, and the standard TradeStudies
         * library imports it too.
         * All three are private, so someone who imports my library doesn't get sum() or collect from me.
         * An input marked [1..*] takes a whole list. That's how a structure hands over all its members' values in one go:
         * members.reliability is the list of every member's R. */
        comment 'Why do the Pf calcs avoid 1 minus?'
        /* Each Pf calc here works from the members' small Pf values and never gets Pf as 1 - R, for the reason given in
         * FundamentalCalculations. The notes on each calc say how. */
        private package Helpers {
            doc /* Math the RBD calcs share. Internal to this package, not part of the library's API. */
            comment 'Why do they exist?'
            /* Two pieces of math the RBD calcs need that the standard library doesn't have: the chance that at least one of several
             * independent events happens, and n choose j. Helpers is private, so nobody importing the library sees these. The calcs
             * below can still call them as Helpers::Name because they sit in the same package. */
            calc def ProbabilityOfAtLeastOne {
                doc /* Probability that at least one of several independent events happens. */
                in q : ProbabilityValue [1..*];
                /* [LLM-SYNTAX] return expression */
                return probability : ProbabilityValue = q->reduce {
                    in a : Real;
                    in b : Real;
                    a + b - a * b
                };
                comment Math
                /* For two independent events, P(A or B) = P(A) + P(B) - P(A)P(B). So the chance at least one of two happens is a + b - ab.
                 * reduce runs that down the list: combine the first two, then combine that answer with the third, and so on.
                 * Example: q = (0.001, 0.002, 0.003). The first two give 0.002998, and that with 0.003 gives 0.005989006. */
                comment 'Why not 1 - product(1 - q)?'
                /* Algebraically it's the same as 1 - (1 - q1)(1 - q2)...(1 - qn), the textbook form for a series system's failure
                 * probability. I don't use the textbook form because it subtracts two numbers that are both nearly 1, and a double
                 * only holds about 16 digits. Two members at 2.1e-16 each, a series Pf of 4.2e-16, would come out 4.44e-16 that way,
                 * and members below about 5.6e-17 each would come out exactly 0. a + b - ab on small numbers never does that subtraction. */
                comment Syntax
                /* The { in a : Real; in b : Real; ... } part is an inline formula with two inputs. reduce keeps feeding it the
                 * running answer and the next value. */
            }
            calc def BinomialCoefficient {
                doc /* n choose j, as a Real. */
                in n : Integer;
                in j : Integer;
                /* [LLM-SYNTAX] return expression */
                return coefficient : Real = if j == 0 ? 1.0 else product(n - j + 1..n) / product(1..j);
                comment Math
                /* n choose j counts the ways to pick which j of n identical members are the working ones.
                 * The formula is n! / (j! (n - j)!), which cancels down to n(n-1)...(n-j+1) / j!.
                 * Example: 3 choose 2 = (2 x 3) / (1 x 2) = 3. There are three ways for two of three units to be the working pair.
                 * 5 choose 2 = (4 x 5) / (1 x 2) = 10. */
                comment Syntax
                /* (n - j + 1)..n is an Integer range, the list n-j+1, ..., n. product() multiplies a list out, so product((n - j + 1)..n)
                 * is the top half and product(1..j) is j!. j = 0 gets its own branch because 1..0 is an empty range, and n choose 0 is 1.
                 * Both products are whole numbers and the division always comes out even, so the answer is the same whether the
                 * evaluator divides Integers exactly or truncates. A running product of fractions would break under truncation:
                 * 3 choose 2 would come out 2. (MSOSA returns a Real, 7/2 = 3.5, but another evaluator might not.) */
            }
        }
        calc def SeriesReliability {
            doc /* All members have to work: R = product of the members' R. */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.4.2.1 Series Configuration";
            }
            in r : ProbabilityValue [1..*];
            return reliability : ProbabilityValue = product(r);
            comment Math
            /* In series, every member has to work, so the series only works if all of them do. With independent members that's
             * the product: R = R1 x R2 x ... x Rn. product() multiplies out the whole list.
             * Example: 0.99 and 0.98 in series give 0.9702. A series is never more reliable than its worst member.
             * With exponential blocks over the same t, it's the same as adding the rates: e^(-λ1 t) x e^(-λ2 t) = e^(-(λ1 + λ2) t).
             * Used by SeriesStructure for R, and by RestorableSeries on availability numbers. */
            comment Check /* 0.99, 0.98, and 0.97 give 0.941094 (HC11). */
        }
        calc def SeriesFailureProbability {
            doc /* The series fails if any member fails: Pf = probability that at least one member fails. */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.4.2.1 Series Configuration";
            }
            in q : ProbabilityValue [1..*];
            /* [LLM-SYNTAX] return expression */
            return failureProbability : ProbabilityValue = Helpers::ProbabilityOfAtLeastOne(q);
            comment Math
            /* That's ProbabilityOfAtLeastOne in Helpers: the same answer as 1 - product(1 - q), without the subtraction from nearly 1.
             * For small numbers the series Pf is about the sum of the members' Pf, which is the quick hand check.
             * Used by SeriesStructure for Pf. */
            comment Check
            /* 0.001, 0.002, and 0.003 give 0.005989006, a little under the plain sum because the sum counts double failures twice (HC12).
             * The nested structure case (HC18) runs it on two sleeves at 1.25e-10 each, which gives 2.5e-10. */
        }
        calc def ParallelReliability {
            doc /* Any one member working is enough: R = 1 - product of the members' (1 - R). */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.4.2.2 Parallel Configuration";
            }
            in r : ProbabilityValue [1..*];
            /* [LLM-SYNTAX] return expression */
            return reliability : ProbabilityValue = 1 - product(r->collect {
                in x : Real;
                1 - x
            });
            comment Math
            /* In parallel, any one member working is enough, so the group only fails if every member fails.
             * Each member fails with probability 1 - R, all of them fail with the product of those, and the group works with 1
             * minus that: R = 1 - (1 - R1)(1 - R2)...(1 - Rn).
             * Example: two members at 0.9 give 1 - (0.1 x 0.1) = 0.99. */
            comment 'Why does ParallelStructure not use it?'
            /* This subtracts from 1 twice. ParallelStructure gets Pf from ParallelFailureProbability and sets R = 1 - Pf instead.
             * It's here for RestorableParallel's availability, which is nowhere near the limits of double precision. */
            comment Syntax /* collect runs the { in x : Real; 1 - x } formula on every value in the list and hands back a new list. */
            comment Check /* 0.9, 0.8, and 0.7 give 1 - (0.1 x 0.2 x 0.3) = 0.994 (HC13). */
        }
        calc def ParallelFailureProbability {
            doc /* A parallel group only fails if every member fails: Pf = product of the members' Pf. */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.4.2.2 Parallel Configuration";
            }
            in q : ProbabilityValue [1..*];
            return failureProbability : ProbabilityValue = product(q);
            comment Math /* Multiplying small numbers keeps them accurate, so this is the one the structures use for Pf. */
            comment Scope /* Assumes independence. Anything that takes out every member at once (common cause) isn't in this number. */
            comment Check /* 0.001, 0.002, and 0.003 give 6e-9 (HC14). */
        }
        calc def KOutOfNReliability {
            doc /* At least k of n identical, independent members work. Takes one member's failure probability q. */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.4.2.3 K-Out-Of-N Configuration";
            }
            in k : Integer;
            in n : Integer;
            in q : ProbabilityValue;
            /* [LLM-SYNTAX] return expression */
            return reliability : ProbabilityValue = sum((k..n)->collect {
                in j : Integer;
                Helpers::BinomialCoefficient(n, j) * (1 - q) ^ j * q ^ (n - j)
            });
            comment Math
            /* k-of-n means the group works as long as at least k of its n members work. For 2-of-3, any two of the three are enough.
             * With q as one member's failure probability, the chance that exactly j members work and the other n - j have failed
             * is C(n,j) (1-q)^j q^(n-j). C(n,j) counts which j are the working ones, (1-q)^j is those j all working, and q^(n-j)
             * is the rest all failed. That's the binomial distribution. The group works for any j from k up to n, so R is the sum.
             * It takes q, not R, so the q^(n-j) terms come straight from the small number.
             * The members have to be identical. k = n is the same as series, and k = 1 is the same as parallel. */
            comment Syntax /* (k..n) is the list k, k+1, ..., n. collect turns each j into its term, and sum() adds the terms up. */
            comment Check /* 2-of-3 with q = 0.01. j = 2 gives 3 x 0.99^2 x 0.01 = 0.029403, j = 3 gives 0.99^3 = 0.970299, so R = 0.999702 (HC15). */
        }
        calc def KOutOfNFailureProbability {
            doc /* Fewer than k of n identical, independent members work. Takes one member's failure probability q. */
            @StandardTrace {
                standardName = "MIL-HDBK-338B";
                clause = "5.4.2.3 K-Out-Of-N Configuration";
            }
            in k : Integer;
            in n : Integer;
            in q : ProbabilityValue;
            /* [LLM-SYNTAX] return expression */
            return failureProbability : ProbabilityValue = sum((0..k - 1)->collect {
                in j : Integer;
                Helpers::BinomialCoefficient(n, j) * (1 - q) ^ j * q ^ (n - j)
            });
            comment Math
            /* The same binomial sum from the other end. The group fails when fewer than k members work, so j runs from 0 to k - 1.
             * Summing from this end gives the small number directly instead of as 1 minus something close to 1. It's the same
             * reason SeriesFailureProbability avoids that subtraction.
             * For small q, 2-of-3 is about 3q^2: it takes two failures, and there are three pairs that can fail. */
            comment Check
            /* 2-of-3 with q = 0.01. j = 0 (all three failed) gives 0.01^3 = 0.000001. j = 1 (only one working) gives
             * 3 x 0.99 x 0.01^2 = 0.000297. So Pf = 0.000298, and 1 - 0.999702 = 0.000298 checks.
             * With q = 1e-6 it's 3q^2 - 2q^3 = 2.999998e-12 (HC16). */
        }
    }
    package BlocksAndStructures {
        doc /* The RBD building blocks: blocks that own a failure rate, and structures that combine members in series, in parallel, or k of n. */
        private import ScalarValues::*;
        private import NumericalFunctions::*;
        comment 'Why this split?'
        /* A ReliabilityItem is anything with a reliability. A ReliabilityBlock owns a failure rate, and its subtypes say which
         * life model turns that rate into R and Pf. The structures only read their members' R, Pf, and rates, so any block or
         * structure can be a member of any structure, except that the Restorable structures take only Restorable members. The Restorable versions add repair and availability, like RAAML 1.1's
         * non-restorable and restorable split. */
        abstract part def PartWithFailureRate {
            doc /* A design part that owns a failure rate. Give your design parts this so RBD blocks can point at them. */
            attribute lambda : FailureRateValue;
        }
        abstract part def ReliabilityItem {
            doc /* Anything with a reliability: one block, or a structure of blocks. */
            attribute exposureTime : ExposureTimeValue;
            attribute reliability : ProbabilityValue;
            attribute failureProbability : ProbabilityValue;
            attribute basicFailureRate : FailureRateValue;
            attribute basicMTBF : MTBFValue = MTBFFromRate(basicFailureRate);
        }
        abstract part def ReliabilityBlock :> ReliabilityItem {
            doc /* One box in an RBD: a failure rate, optionally narrowed to one failure mode. The subtypes say which life model turns it into R and Pf. */
            ref part designPart : PartWithFailureRate [0..1];
            attribute lambda : FailureRateValue;
            attribute failureModeRatio : FailureModeRatioValue default 1.0;
            attribute failureModeRate : FailureRateValue = failureModeRatio * lambda;
            comment 'Why is the life model a subtype?'
            /* The structures only combine each member's R and Pf, so a block with a different life model drops into any structure
             * without changing the rest of the library. ExponentialBlock is the only one so far. A Weibull block would sit next to
             * it and use WeibullReliability and WeibullFailureProbability. It would also have to say what its basicFailureRate is, since basic MTBF is worked out from that. */
            comment Syntax
            /* designPart is a ref, not a part: the block points at the design part instead of owning a copy.
             * failureModeRatio defaults to 1, the whole rate. */
        }
        part def ExponentialBlock :> ReliabilityBlock {
            doc /* Constant failure rate: R = e^(-λt) and Pf = 1 - e^(-λt), with λ the mode rate. The baseline life model. */
            attribute :>> reliability = ExponentialReliability(failureModeRate, exposureTime);
            attribute :>> failureProbability = ExponentialFailureProbability(failureModeRate, exposureTime);
            attribute :>> basicFailureRate = lambda;
            comment 'Why is basicFailureRate the whole λ?' /* For logistics any failure pulls the part, whichever mode it is. */
        }
        abstract part def ReliabilityStructure :> ReliabilityItem {
            doc /* A group of members combined by one rule. The subtypes say which rule. */
            abstract part members : ReliabilityItem [1..*];
            /* [LLM-SYNTAX] exposureTime expression */
            attribute :>> exposureTime = members.exposureTime#(1);
            comment Syntax /* Every part in an RBD structure has to be declared :> members, or the math won't see it. */
            comment 'Why one exposure time?'
            /* I assume one exposure time per RBD. A structure reports its first member's exposure time, which gives it an exposure
             * time for the per-hour requirement to divide by. Nothing checks that the other members match, so give every block in
             * an RBD the same exposure time. */
            comment Scope
            /* A latent failure in parallel with an evident one needs the per-flight treatment of latent failures in the
             * safety-assessment guidance, which this library doesn't do. */
        }
        part def SeriesStructure :> ReliabilityStructure {
            doc /* All members have to work. */
            attribute :>> reliability = SeriesReliability(members.reliability);
            attribute :>> failureProbability = SeriesFailureProbability(members.failureProbability);
            attribute :>> basicFailureRate = sum(members.basicFailureRate);
        }
        part def ParallelStructure :> ReliabilityStructure {
            doc /* Active redundancy: any one member working is enough. */
            attribute :>> failureProbability = ParallelFailureProbability(members.failureProbability);
            attribute :>> reliability = 1 - failureProbability;
            attribute :>> basicFailureRate = sum(members.basicFailureRate);
            comment 'Why does R come from Pf?' /* Pf is the small number here, so it's computed directly and R = 1 - Pf. R near 1 is fine to get by subtraction. */
        }
        /* [LLM-SYNTAX] KOutOfNStructure */
        part def KOutOfNStructure :> ReliabilityStructure {
            doc /* At least k of n identical members have to work. */
            attribute k : Integer;
            attribute n : Integer;
            attribute memberFailureProbability : ProbabilityValue = members.failureProbability#(1);
            attribute :>> reliability = KOutOfNReliability(k, n, memberFailureProbability);
            attribute :>> failureProbability = KOutOfNFailureProbability(k, n, memberFailureProbability);
            attribute :>> basicFailureRate = n * members.basicFailureRate#(1);
            assert constraint kWithinN {
                k >= 1 and k <= n
            }
            comment Syntax
            /* Identical members only (same λ, same exposure), like RAAML's HomogeneousKofN. I model one representative member with
             * multiplicity [n]. The math reads the first member and uses n. n and the multiplicity are set separately, and nothing checks that they match. */
            comment Math /* A group of identical parts in series is k = n. In parallel it's k = 1. */
        }
        abstract part def RestorableItem :> ReliabilityItem {
            doc /* An item that gets repaired, so it also has a steady-state availability. */
            attribute availability : ProbabilityValue;
        }
        part def RestorableBlock :> ExponentialBlock, RestorableItem {
            doc /* A constant-rate block with a repair time: A = MTBF / (MTBF + MTTR). */
            attribute mttr : MTTRValue;
            attribute :>> availability = SteadyStateAvailability(basicMTBF, mttr);
            comment 'Why only constant rate?' /* RestorableBlock takes its MTBF from 1/λ, so it only covers the constant-rate block. A wear-out block would need its mean life as the uptime instead. */
        }
        /* [LLM-SYNTAX] RestorableSeries */
        part def RestorableSeries :> SeriesStructure, RestorableItem {
            doc /* Series structure of restorable members. */
            abstract part :>> members : RestorableItem [1..*];
            attribute :>> availability = SeriesReliability(members.availability);
        }
        /* [LLM-SYNTAX] RestorableParallel */
        part def RestorableParallel :> ParallelStructure, RestorableItem {
            doc /* Parallel structure of restorable members. */
            abstract part :>> members : RestorableItem [1..*];
            attribute :>> availability = ParallelReliability(members.availability);
        }
        /* [LLM-SYNTAX] RestorableKOutOfN */
        part def RestorableKOutOfN :> KOutOfNStructure, RestorableItem {
            doc /* k-of-n structure of identical restorable members. */
            abstract part :>> members : RestorableItem [1..*];
            attribute :>> availability = KOutOfNReliability(k, n, 1 - members.availability#(1));
        }
        comment 'Why do the restorable structures reuse the reliability calcs?'
        /* With independent members, availability combines the same way reliability does.
         * Two supertypes (:> A, B) make a RestorableSeries both a SeriesStructure and a RestorableItem. Same pattern as RAAML's
         * RestorableInSeries. */
    }
    package ReliabilityRequirements {
        doc /* Reusable reliability requirement defs. Each has a subject and a require constraint, so a satisfy can be evaluated. */
        private import ScalarValues::*;
        private import SequenceFunctions::*;
        comment Syntax /* The subject is always called rbd, never item, because item is a SysML keyword. */
        comment 'Why is the actual value an attribute?'
        /* Every def has the same shape as the spec's MaximumMass example: an actual value read off the subject, a required value
         * the usage fills in, and a constraint comparing the two. The actual value is an attribute of the requirement, so after
         * Evaluate it shows next to the satisfy, not just the pass or fail. */
        requirement def ReliabilityRequirement {
            doc /* The subject's mission reliability shall be no less than the required value. */
            subject rbd : ReliabilityItem;
            attribute actualReliability : ProbabilityValue = rbd.reliability;
            attribute requiredReliability : ProbabilityValue;
            require constraint {
                actualReliability >= requiredReliability
            }
        }
        requirement def FailureProbabilityRequirement {
            doc /* The subject's failure probability over its exposure time shall be less than the limit. */
            subject rbd : ReliabilityItem;
            attribute actualFailureProbability : ProbabilityValue = rbd.failureProbability;
            attribute maxFailureProbability : ProbabilityValue;
            require constraint {
                actualFailureProbability < maxFailureProbability
            }
        }
        requirement def ProbabilityPerFlightHourRequirement {
            doc /* The subject's average failure probability per hour of exposure shall be less than the limit. */
            subject rbd : ReliabilityItem;
            attribute actualProbabilityPerHour : ProbabilityPerHourValue = ProbabilityPerHour(rbd.failureProbability, rbd.exposureTime);
            attribute maxProbabilityPerHour : ProbabilityPerHourValue;
            require constraint {
                actualProbabilityPerHour < maxProbabilityPerHour
            }
            comment Scope
            /* This is the per-flight-hour value in the safety-assessment sense only when the subject's exposure is one flight of
             * mean duration. See ProbabilityPerHour. */
        }
        requirement def MTBFRequirement {
            doc /* The subject's basic MTBF (every failure counts) shall be greater than the required value. */
            subject rbd : ReliabilityItem;
            attribute actualMTBF : MTBFValue = rbd.basicMTBF;
            attribute requiredMTBF : MTBFValue;
            require constraint {
                actualMTBF > requiredMTBF
            }
        }
        requirement def AvailabilityRequirement {
            doc /* The subject's steady-state availability shall be no less than the required value. */
            subject rbd : RestorableItem;
            attribute actualAvailability : ProbabilityValue = rbd.availability;
            attribute requiredAvailability : ProbabilityValue;
            require constraint {
                actualAvailability >= requiredAvailability
            }
        }
        requirement def RedundancyLevelRequirement {
            doc /* The subject shall have at least the required number of independent levels, that is, parallel members. */
            subject rbd : ParallelStructure;
            attribute actualLevels : Integer = size(rbd.members);
            attribute requiredLevels : Integer;
            require constraint {
                actualLevels >= requiredLevels
            }
            comment Syntax /* Counts declared members, so write each level out as its own part, not one part with a multiplicity. The count can't tell whether the levels are independent. That stays an assumption. */
        }
        requirement def ExposureLimitRequirement {
            doc /* The subject's exposure time shall not exceed the limit, on the assumption that its failures are found at least that often. */
            subject rbd : ReliabilityItem;
            attribute actualExposure : ExposureTimeValue = rbd.exposureTime;
            attribute maxExposure : ExposureTimeValue;
            require constraint {
                actualExposure <= maxExposure
            }
        }
    }
    package Analyses {
        doc /* Analysis and verification case defs: evaluate an RBD, trade alternatives, and verify requirements by analysis. */
        private import ScalarValues::*;
        private import NumericalFunctions::*;
        private import TradeStudies::*;
        private import VerificationCases::*;
        /* [LLM-SYNTAX] RBDAnalysis */
        analysis def RBDAnalysis {
            doc /* Evaluates one RBD over its exposure time: reliability, failure probability, basic MTBF, and failure probability per hour. */
            subject rbd : ReliabilityItem;
            objective rbdAnalysisObjective {
                doc /* Find R and Pf for the subject, so its requirements get checked against real numbers. */
            }
            attribute missionReliability : ProbabilityValue = rbd.reliability;
            attribute failureProbability : ProbabilityValue = rbd.failureProbability;
            attribute basicMTBF : MTBFValue = rbd.basicMTBF;
            return failureProbabilityPerHour : ProbabilityPerHourValue = ProbabilityPerHour(rbd.failureProbability, rbd.exposureTime);
            comment 'Why an analysis case?'
            /* The RBD already works out its own numbers. The analysis case adds what is being analyzed (subject), why
             * (objective), and which number is the answer (return). */
        }
        analysis def RedundancyTradeStudy :> TradeStudy {
            doc /* Picks the RBD alternative with the lowest failure probability. */
            subject alternatives : ReliabilityItem [1..*] :>> studyAlternatives;
            objective :>> tradeStudyObjective : MinimizeObjective {}
            calc :>> evaluationFunction {
                in part candidate :>> alternative : ReliabilityItem;
                return :>> result : ProbabilityValue = candidate.failureProbability;
            }
            return part :>> selectedAlternative : ReliabilityItem;
            comment Syntax /* Built on the standard TradeStudies library, with the same structure as the trade study in Dassault's Car Braking Analysis sample. */
            comment 'Why minimize Pf?'
            /* Near 1, R has already lost the digits that tell alternatives apart. Pf 4.2e-16 shows as R = 0.9999999999999996,
             * and a Pf below about 5.6e-17 rounds to exactly 1. */
        }
        verification def RBDVerification {
            doc /* Base for verifying reliability requirements against an RBD. Defaults to verification by analysis. */
            @VerificationMethod { kind = VerificationMethodKind::analyze; }
            subject rbd : ReliabilityItem;
            return verdict : VerdictKind;
            comment Syntax
            /* To use it: specialize it, put verify <requirement> in the objective, and give verdict a PassIf(...).
             * The verdict kinds are pass, fail, inconclusive, and error, same as a v1 test case verdict. */
        }
        verification def ReferenceValueCheck :> RBDVerification {
            doc /* Pass if a computed number matches a reference number (a hand calc or a published figure) within a relative tolerance. */
            subject :>> rbd;
            in attribute computed : Real;
            in attribute reference : Real;
            in attribute relativeTolerance : Real default 1.0E-12;
            return :>> verdict = PassIf(abs(computed - reference) <= relativeTolerance * abs(reference));
            comment Syntax
            /* subject :>> rbd comes first on purpose. Parameters line up by position when one case def specializes another, and
             * the subject is the first one. Without that line, computed would sit in first place and redefine rbd. */
            comment 'Why 1e-12?'
            /* One part per trillion, the same default as the hand-calc cases in Verification. About 12 digits have to agree, and a
             * double holds about 16. */
        }
    }
}
