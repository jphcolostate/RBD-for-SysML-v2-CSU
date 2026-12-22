package Verification {
    doc /* Checks on ReliabilityLibrary: hand-calculated reference cases for every calc and for most of the block and structure defs. Nothing imports this package. */
    private import ReliabilityLibrary::*;
    package HandCalcCases {
        doc /* Known inputs, the library's answer, and the hand-calculated answer it should match. One or more cases per calc, and cases for every block and structure def except RestorableParallel and RestorableKOutOfN. */
        private import ScalarValues::*;
        private import NumericalFunctions::*;
        comment Usage
        /* To check a case, evaluate it and read passed. The Model Evaluation console rounds to 4 decimal places by default, so the comparison is done in the model.
         * computedText is the calc's answer at full precision, because ToString doesn't round.
         * Expected values are column O of RBD_Excel_Calcs_Verify.xlsx, the Excel hand calc, at Excel's 15 significant digits.
         * Each case's short name (HC01, HC02, ...) is its row ID in that workbook. */
        comment 'Why these cases?'
        /* At least one case per public calc, and at least one for every structure type except the two named below, so a failure
         * points at one or two defs.
         * Both branches of OneMinusExpOfNegative run somewhere: the series in HC03, HC07, and HC09, the plain formula in HC02.
         * The private Helpers run inside SeriesFailureProbability and the k-out-of-n calcs. RestorableParallel and RestorableKOutOfN reuse calcs
         * already tested here, so they have no case of their own. */
        /* [LLM-SYNTAX] HandCalcCase */
        part def HandCalcCase {
            doc /* Compares a calc's answer with a hand-calculated value, as relative error in parts per trillion (ppt). */
            attribute computed : Real;
            attribute expected : Real;
            attribute tolerancePPT : Real default 1.0;
            attribute errorPPT : Real = (computed / expected - 1) * 1.0E12;
            attribute passed : Boolean = abs(errorPPT) <= tolerancePPT;
            attribute computedText : String = RealFunctions::ToString(computed);
            comment 'Why parts per trillion?'
            /* 1.0E12 scales the relative error to parts per trillion, so a tiny error shows up past the console's default 4-decimal
             * rounding instead of displaying as 0.0000. 1 ppt means about 12 digits agree. A double holds about 16, so a correct
             * calc normally lands far inside that. All 20 cases keep the default of 1 ppt. */
        }
        package FundamentalCases {
            doc /* Cases for FundamentalCalculations. */
            part <HC01> caseExponentialReliability : HandCalcCase {
                doc /* ExponentialReliability. λ = 2e-5 /h, t = 1000.0 h, so R = e^(-0.02). */
                attribute lambda : FailureRateValue = 2.0E-5;
                attribute t : ExposureTimeValue = 1000.0;
                attribute :>> computed = ExponentialReliability(lambda, t);
                attribute :>> expected = 0.980198673306755;
                comment Syntax
                /* The inputs are separate attributes so they show up in the console output and in views. Passing bare numbers
                 * into the calc would hide them. */
            }
            part <HC02> caseExponentialFailureProbability : HandCalcCase {
                doc /* ExponentialFailureProbability. Same λ and t as HC01, so Pf = 1 - e^(-0.02). */
                attribute lambda : FailureRateValue = 2.0E-5;
                attribute t : ExposureTimeValue = 1000.0;
                attribute :>> computed = ExponentialFailureProbability(lambda, t);
                attribute :>> expected = 0.0198013266932447;
            }
            part <HC03> caseExponentialFailureProbabilitySmallLambdaT : HandCalcCase {
                doc /* ExponentialFailureProbability at small λt. λ = 1e-6 /h over a 1.5 h flight, so Pf = 1 - e^(-1.5e-6), just under 1.5e-6. */
                attribute lambda : FailureRateValue = 1.0E-6;
                attribute t : ExposureTimeValue = 1.5;
                attribute :>> computed = ExponentialFailureProbability(lambda, t);
                attribute :>> expected = 1.49999887500056E-6;
                comment 'Why this case?'
                /* λt = 1.5e-6 goes through the series branch of OneMinusExpOfNegative. The plain 1 - e^(-x) would miss by 1.29 ppt
                 * here, which is more than the tolerance. The workbook uses the series too, so it doesn't share that loss. */
            }
            part <HC04> caseMTBFFromRate : HandCalcCase {
                doc /* MTBFFromRate. λ = 2e-5 /h, so MTBF = 50,000 h. */
                attribute lambda : FailureRateValue = 2.0E-5;
                attribute :>> computed = MTBFFromRate(lambda);
                attribute :>> expected = 50000.0;
            }
            part <HC05> caseSteadyStateAvailability : HandCalcCase {
                doc /* SteadyStateAvailability. MTBF = 1000.0 h, MTTR = 10 h, so A = 1000 / 1010. */
                attribute mtbf : MTBFValue = 1000.0;
                attribute mttr : MTTRValue = 10.0;
                attribute :>> computed = SteadyStateAvailability(mtbf, mttr);
                attribute :>> expected = 0.99009900990099;
            }
            part <HC06> caseProbabilityPerHour : HandCalcCase {
                doc /* ProbabilityPerHour. Pf = 1.5e-6 over 1.5 h, so 1e-6 per hour. */
                attribute q : ProbabilityValue = 1.5E-6;
                attribute t : ExposureTimeValue = 1.5;
                attribute :>> computed = ProbabilityPerHour(q, t);
                attribute :>> expected = 1.0E-6;
            }
            part <HC07> caseOneMinusExpOfNegativeAtSwitch : HandCalcCase {
                doc /* OneMinusExpOfNegative, series branch just under the switch at 1e-3, where the left-out terms are largest. x = 9.99e-4. */
                attribute x : Real = 9.99E-4;
                attribute :>> computed = OneMinusExpOfNegative(x);
                attribute :>> expected = 9.98501165625675E-4;
            }
            part <HC08> caseWeibullReliability : HandCalcCase {
                doc /* WeibullReliability. t = 1000.0 h, η = 1e4 h, β = 1.5, so R = e^(-(0.1^1.5)). */
                attribute t : ExposureTimeValue = 1000.0;
                attribute eta : WeibullScaleValue = 10000.0;
                attribute beta : WeibullShapeValue = 1.5;
                attribute :>> computed = WeibullReliability(t, eta, beta);
                attribute :>> expected = 0.968871994340075;
            }
            part <HC09> caseWeibullFailureProbabilityTiny : HandCalcCase {
                doc /* WeibullFailureProbability over one flight for a wear-out item. t = 1.5 h, η = 1e6 h, β = 3, so Pf = (1.5e-6)^3 = 3.375e-18. */
                attribute t : ExposureTimeValue = 1.5;
                attribute eta : WeibullScaleValue = 1000000.0;
                attribute beta : WeibullShapeValue = 3.0;
                attribute :>> computed = WeibullFailureProbability(t, eta, beta);
                attribute :>> expected = 3.375E-18;
                comment 'Why this case?' /* The plain 1 - e^(-x) gives exactly 0 here, with x = (t/η)^β. */
            }
            part <HC10> caseWeibullMeanLife : HandCalcCase {
                doc /* WeibullMeanLife, the one Jython calc. η = 1000 h, β = 2, so the mean life is 1000 x Γ(1.5) = 1000 x sqrt(π)/2. */
                attribute eta : WeibullScaleValue = 1000.0;
                attribute beta : WeibullShapeValue = 2.0;
                attribute :>> computed = WeibullMeanLife(eta, beta);
                attribute :>> expected = 886.226925452758;
                comment 'Why this case?' /* It's the only case that runs a script. If it errors while the others pass, the problem is the Python call, not the math. */
            }
        }
        package AggregateCases {
            doc /* Cases for AggregateCalculations. The private Helpers are tested through the calcs that call them. */
            part <HC11> caseSeriesReliability : HandCalcCase {
                doc /* SeriesReliability. 0.99 x 0.98 x 0.97. */
                attribute r : ProbabilityValue [3] = (0.99, 0.98, 0.97);
                attribute :>> computed = SeriesReliability(r);
                attribute :>> expected = 0.941094;
            }
            part <HC12> caseSeriesFailureProbability : HandCalcCase {
                doc /* SeriesFailureProbability through ProbabilityOfAtLeastOne. 1 - (0.999)(0.998)(0.997). */
                attribute q : ProbabilityValue [3] = (0.001, 0.002, 0.003);
                attribute :>> computed = SeriesFailureProbability(q);
                attribute :>> expected = 0.005989006;
            }
            part <HC13> caseParallelReliability : HandCalcCase {
                doc /* ParallelReliability. 1 - (0.1 x 0.2 x 0.3). */
                attribute r : ProbabilityValue [3] = (0.9, 0.8, 0.7);
                attribute :>> computed = ParallelReliability(r);
                attribute :>> expected = 0.994;
            }
            part <HC14> caseParallelFailureProbability : HandCalcCase {
                doc /* ParallelFailureProbability. 0.001 x 0.002 x 0.003. */
                attribute q : ProbabilityValue [3] = (0.001, 0.002, 0.003);
                attribute :>> computed = ParallelFailureProbability(q);
                attribute :>> expected = 6.0E-9;
            }
            /* [LLM-SYNTAX] HC15 */
            part <HC15> caseKOutOfNReliability : HandCalcCase {
                doc /* KOutOfNReliability. 2-of-3 with q = 0.01, so 3 x 0.99^2 x 0.01 + 0.99^3. */
                attribute k : Integer = 2;
                attribute n : Integer = 3;
                attribute q : ProbabilityValue = 0.01;
                attribute :>> computed = KOutOfNReliability(k, n, q);
                attribute :>> expected = 0.999702;
            }
            /* [LLM-SYNTAX] HC16 */
            part <HC16> caseKOutOfNFailureProbabilitySmall : HandCalcCase {
                doc /* KOutOfNFailureProbability with a small q. 2-of-3 with q = 1e-6, so 3q^2 - 2q^3. */
                attribute k : Integer = 2;
                attribute n : Integer = 3;
                attribute q : ProbabilityValue = 1.0E-6;
                attribute :>> computed = KOutOfNFailureProbability(k, n, q);
                attribute :>> expected = 2.999998E-12;
            }
        }
        package StructureCases {
            doc /* Small RBDs built from the library's block and structure defs. These test feature chains like members.reliability and nested structures, not just the calcs. */
            comment Syntax
            /* Each RBD is a part def, and each case owns one part typed by it, so several cases can check different numbers off the
             * same RBD. Every block sets its own exposure time, and the structures read theirs off their members. */
            /* [LLM-SYNTAX] TwoOfThree */
            part def TwoOfThree :> KOutOfNStructure {
                doc /* 2-of-3 identical blocks, λ = 1e-4 /h over 100 h, modeled as one representative member with multiplicity 3. */
                attribute :>> k = 2;
                attribute :>> n = 3;
                part unit : ExponentialBlock [3] :> members {
                    attribute :>> lambda = 1.0E-4;
                    attribute :>> exposureTime = 100.0;
                }
            }
            /* [LLM-SYNTAX] ThreeLocksInParallel */
            part def ThreeLocksInParallel :> ParallelStructure {
                doc /* Three lock layers in parallel, each λ = 1e-6 /h over a 500 h check interval. */
                part primary : ExponentialBlock :> members {
                    attribute :>> lambda = 1.0E-6;
                    attribute :>> exposureTime = 500.0;
                }
                part secondary : ExponentialBlock :> members {
                    attribute :>> lambda = 1.0E-6;
                    attribute :>> exposureTime = 500.0;
                }
                part tertiary : ExponentialBlock :> members {
                    attribute :>> lambda = 1.0E-6;
                    attribute :>> exposureTime = 500.0;
                }
            }
            /* [LLM-SYNTAX] TwoSleevesInSeries */
            part def TwoSleevesInSeries :> SeriesStructure {
                doc /* Two ThreeLocksInParallel groups in series, the same shape as the three-layer stay-stowed RBD. */
                part sleeveA : ThreeLocksInParallel :> members;
                part sleeveB : ThreeLocksInParallel :> members;
            }
            /* [LLM-SYNTAX] TwoRestorableInSeries */
            part def TwoRestorableInSeries :> RestorableSeries {
                doc /* Two repaired blocks in series: λ = 1e-3 /h with MTTR 10 h, and λ = 2e-3 /h with MTTR 5 h. */
                part firstBlock : RestorableBlock :> members {
                    attribute :>> lambda = 0.001;
                    attribute :>> mttr = 10.0;
                    attribute :>> exposureTime = 1000.0;
                }
                part secondBlock : RestorableBlock :> members {
                    attribute :>> lambda = 0.002;
                    attribute :>> mttr = 5.0;
                    attribute :>> exposureTime = 1000.0;
                }
            }
            part <HC17> caseKOutOfNStructureFailureProbability : HandCalcCase {
                doc /* TwoOfThree failure probability. With q = 1 - e^(-0.01), Pf = 3q^2 - 2q^3. */
                part rbd : TwoOfThree;
                attribute :>> computed = rbd.failureProbability;
                attribute :>> expected = 2.95047176750447E-4;
            }
            part <HC18> caseNestedStructureFailureProbability : HandCalcCase {
                doc /* TwoSleevesInSeries failure probability. Each sleeve fails with q^3, q = 1 - e^(-5e-4), and the two sleeves are in series. */
                part rbd : TwoSleevesInSeries;
                attribute :>> computed = rbd.failureProbability;
                attribute :>> expected = 2.49812578085967E-10;
            }
            part <HC19> caseNestedStructureExposureTime : HandCalcCase {
                doc /* TwoSleevesInSeries exposure time, read up through two levels of structure from the locks. */
                part rbd : TwoSleevesInSeries;
                attribute :>> computed = rbd.exposureTime;
                attribute :>> expected = 500.0;
            }
            part <HC20> caseRestorableSeriesAvailability : HandCalcCase {
                doc /* TwoRestorableInSeries availability, (1000 / 1010) x (500 / 505). */
                part rbd : TwoRestorableInSeries;
                attribute :>> computed = rbd.availability;
                attribute :>> expected = 0.980296049406921;
            }
        }
    }
}
