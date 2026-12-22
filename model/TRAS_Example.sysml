package TRAS_Example {
    doc /* Case study: an electromechanical thrust reverser actuation system (TRAS), adapted from the system in Narsinghani's 2021 Colorado State University thesis. */
    private import ReliabilityLibrary::*;
    package MissionAssumptions {
        doc /* Mission numbers every RBD shares. */
        attribute meanFlightTime : ExposureTimeValue = 1.5 {
            doc /* Mean flight duration in hours. It's every block's exposure and what the per-flight-hour numbers divide by. */
            comment 'Why 1.5 h?'
            /* This seems reasonable for short-haul transport. FAA utilization data puts regional jets and small narrow-bodies
             * at about 1.5 to 2 h of block time per departure (block hours over departures in Table 3-6, year ended June 2023):
             * https://www.faa.gov/regulations_policies/policy_guidance/benefit_cost/econ-value-section-3-capacity.pdf */
        }
    }
    package TRASComponents {
        doc /* The TRAS line-replaceable units (LRUs): one part def each, and one part of each kind for the RBD blocks to point at. */
        comment 'Why is the source on the def?'
        /* Each def owns one failure rate, and its DataOrigination says where that rate came from. It's on the def so it shows
         * in the def's metadata compartment in a view. */
        comment Sources
        /* The LRUs follow Narsinghani's TRAS LRU catalog for the mechanically synchronized variant (M-Sync), with two additions.
         * The catalog lists a dummy tertiary lock but no primary or secondary lock. I add those two as parts of their own so
         * the stay-stowed RBD can count each lock level. */
        comment 'Why AUC?'
        /* Every unit is tagged with MIL-HDBK-217F's airborne, uninhabited, cargo environment. That's the one for areas of a
         * transport aircraft the crew can't occupy in flight and where temperature, pressure, and shock aren't controlled,
         * which describes the nacelle. I put the control units there too for simplicity.
         * The tag doesn't change any rate yet. It matters once a rate comes from a 217F parts count or some other model. */
        abstract part def StowLock :> PartWithFailureRate {
            doc /* A lock that holds a sleeve stowed. Its failures split into failing to hold, which takes away one layer against an unwanted deploy, and failing to release, which stops a commanded deploy. */
            attribute failToHoldRatio : FailureModeRatioValue default 0.5;
            attribute failToReleaseRatio : FailureModeRatioValue default 0.5;
            @DataOrigination {
                source = "Engineering allocation";
                section = "none";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::allocated;
                note = "Covers the two mode ratios. Even split as an estimate.";
            }
            comment 'Why these ratios?' /* All three locks get the same split for now, so it's written once. A lock with real mode data redefines its own. */
            comment Sources
            /* The background of US Patent 10,907,576 (thrust reverser tertiary locking system) describes one arrangement: primary
             * locks on the actuators, the secondary lock on a power drive unit, and the tertiary lock on the reverser itself.
             * M-Sync has no power drive unit, and this model doesn't say where the secondary lock is mounted, because the
             * computation of the RBD doesn't depend on the physical location of the mount to show its intent. */
        }
        part def PrimaryLock :> StowLock {
            doc /* Primary lock. First of the three lock levels on a sleeve. */
            attribute :>> lambda = 1.0E-5;
            @DataOrigination {
                source = "Engineering allocation";
                section = "none";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::allocated;
                note = "Estimate of failure rate.";
            }
        }
        part def SecondaryLock :> StowLock {
            doc /* Secondary lock. Second of the three lock levels on a sleeve. */
            attribute :>> lambda = 1.0E-5;
            @DataOrigination {
                source = "Engineering allocation";
                section = "none";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::allocated;
                note = "Estimate of failure rate.";
            }
        }
        part def TertiaryLock :> StowLock {
            doc /* Tertiary lock. Third lock level, on the reverser structure itself. */
            attribute :>> lambda = 5.0E-6;
            @DataOrigination {
                source = "Engineering allocation";
                section = "none";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::allocated;
                note = "Estimate of failure rate.";
            }
        }
        part def LockPositionSwitch :> PartWithFailureRate {
            doc /* Proximity switch that reads a lock's position. Six in the TRAS. */
            attribute :>> lambda = 1.0E-6;
            @DataOrigination {
                source = "Honeywell, Aerospace Proximity Sensors IHM Series datasheet";
                section = "Table 1: MTBF, over 1,000,000 flight hours";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::published;
                note = "The datasheet gives MTBF as a lower bound, so this rate is an upper bound.";
            }
            comment Sources
            /* The datasheet lists thrust reverser stowed and deployed status as an application:
             * https://www.mouser.com/datasheet/2/187/HWSC_S_A0003489456_1-3073308.pdf */
        }
        part def BallScrewActuator :> PartWithFailureRate {
            doc /* Ball screw actuator with its own motor (independent drive). Four in the TRAS. */
            attribute :>> lambda = 5.02E-5;
            @DataOrigination {
                source = "Zhu, Cox, Xu, Gerada, Li, Design Considerations of Fault-Tolerant Electromechanical Actuator Systems for More Electric Aircraft (MEA), ECCE 2018";
                section = "Section II.B, linear EMA rate from NPRD-2011";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::published;
                note = "Merged rate for a military-quality linear EMA.";
            }
            comment Sources /* Open copy of Zhu et al.: https://nottingham-repository.worktribe.com/OutputFile/1630972 */
        }
        part def MotorControlUnit :> PartWithFailureRate {
            doc /* Motor control unit (MCU). Drives one actuator's motor. Four in M-Sync. */
            attribute :>> lambda = 8.6E-5;
            @DataOrigination {
                source = "Zhu, Cox, Xu, Gerada, Li, Design Considerations of Fault-Tolerant Electromechanical Actuator Systems for More Electric Aircraft (MEA), ECCE 2018";
                section = "Section II.B, controller and inverter rate from Sadeghi and Lyons 1992";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::published;
                note = "An early-1990s figure, likely overly conservative for a modern unit. A 217F parts count could replace it.";
            }
        }
        part def SyncShaft :> PartWithFailureRate {
            doc /* Shaft that keeps a sleeve's actuators in step. Two in M-Sync. */
            attribute :>> lambda = 2.0E-6;
            @DataOrigination {
                source = "Engineering allocation";
                section = "none";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::allocated;
                note = "Estimate of failure rate.";
            }
        }
        part def SystemControlUnit :> PartWithFailureRate {
            doc /* System control unit (ECU). One in the TRAS. */
            attribute :>> lambda = 2.5E-5;
            @DataOrigination {
                source = "Engineering allocation";
                section = "none";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::allocated;
                note = "Estimate of failure rate.";
            }
        }
        part def LVDTChannel :> PartWithFailureRate {
            doc /* LVDT or RVDT position channel. Four in the TRAS. */
            attribute :>> lambda = 1.0E-6;
            @DataOrigination {
                source = "Honeywell, Aerospace Linear Variable Differential Transformers datasheet";
                section = "MTBF, 1 million hours minimum";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::published;
                note = "The datasheet gives MTBF as a lower bound, so this rate is an upper bound.";
            }
            comment Sources /* https://prod-edam.honeywell.com/content/dam/honeywell-edam/sps/siot/en-gb/products/sensors/motion-position-sensors/aerospace-position-measurement/common/documents/sps-siot-aero-lvdt-datasheet-ciid-169355.pdf */
        }
        part def WiringHarness :> PartWithFailureRate {
            doc /* The TRAS wiring harness. One for the system. */
            attribute :>> lambda = 5.0E-6;
            @DataOrigination {
                source = "Engineering allocation";
                section = "none";
                environment = MilHdbk217FEnvironment::AUC;
                basis = DataBasis::allocated;
                note = "Estimate of failure rate.";
            }
        }
        part lineReplaceableUnits {
            doc /* One part of each LRU kind. The RBD blocks point at these to read their failure rates. */
            part primaryLock : PrimaryLock;
            part secondaryLock : SecondaryLock;
            part tertiaryLock : TertiaryLock;
            part lockPositionSwitch : LockPositionSwitch;
            part ballScrewActuator : BallScrewActuator;
            part motorControlUnit : MotorControlUnit;
            part syncShaft : SyncShaft;
            part systemControlUnit : SystemControlUnit;
            part lvdtChannel : LVDTChannel;
            part wiringHarness : WiringHarness;
            comment 'Why one of each?'
            /* The evaluator only reads a value through a pointer that is bound to an actual part. A pointer that is only typed by a
             * def has nothing to read. Every unit of one kind has the same rate, so one part per kind is enough, and both sleeves
             * share it. */
        }
    }
    package TRASRequirements {
        doc /* The TRAS reliability requirements. They carry Narsinghani's IDs, names, and text, plus one requirement derived from them. The stay-stowed RBD checks three. Total MTBF and Overall System Reliability wait on a deploy RBD. */
        private import MissionAssumptions::*;
        requirement <'L2.2.23'> 'Probability of Failure' {
            doc /* TRAS composite probability of failure shall be less than 1e^-9 */
            comment Scope
            /* Kept as written apart from one spelling fix (the thesis prints less then), with no time base, so nothing satisfies it directly. The requirement derived from it is the one the
             * model checks. */
        }
        requirement <'TRAS-D1'> 'Probability of IAD per Flight Hour' : ProbabilityPerFlightHourRequirement {
            doc /* The probability of inadvertent in-flight deployment (IAD) shall be less than 1e-9 per flight hour. */
            attribute :>> maxProbabilityPerHour = 1.0E-9;
            comment Sources
            /* Derived from Probability of Failure (L2.2.23). I interpreted its 1e-9 as per flight hour and put it on the stay-stowed
             * function, since IAD is the failure that number matters for.
             * FAA AC 25.933-1 para 7.3.1 allows certification on reliability alone below 1e-9 per flight hour:
             * https://www.faa.gov/documentLibrary/media/Advisory_Circular/AC_25.933-1.pdf */
        }
        requirement <'L1.3.4'> 'Safety Against IAD' : RedundancyLevelRequirement {
            doc /* TRAS shall provide 3 levels of safety against IAD. */
            attribute :>> requiredLevels = 3;
        }
        requirement <'L1.3.5'> 'Detect failure condition before IAD' : ExposureLimitRequirement {
            doc /* TRAS shall assure that there are 3 unrelated failures before IAD movement with each contributing failure condition detectable within a flight cycle. */
            attribute :>> maxExposure = meanFlightTime;
            comment Scope
            /* The exposure limit checks the second half: each lock's failure has to show up within one flight. The three failures
             * in the first half are what Safety Against IAD counts. The check only compares the exposure time I gave each lock with one flight. That a failure really is caught in that time is the assumption on TRASBlock. */
            comment Sources
            /* FAA AC 25.933-1 para 8.2.8 says much the same for new designs: where two failures together could cause a catastrophic
             * reversal, neither can go undetected for more than one flight. */
        }
        requirement <'L2.2.1'> 'Total MTBF' : MTBFRequirement {
            doc /* TRAS shall achieve MTBF greater than 9000 Mission Flight Hours */
            attribute :>> requiredMTBF = 9000.0;
        }
        requirement <'L2.2.2'> 'Overall System Reliability' : ReliabilityRequirement {
            doc /* TRAS shall achieve overall system reliability no less than 0.9 */
            attribute :>> requiredReliability = 0.9;
            comment Scope /* Narsinghani gives no exposure time for this. The roll-up in the thesis evaluates R over one hour. Nothing in this model checks it. */
        }
        #RequirementDerivation::derivation connection {
            end #RequirementDerivation::original requirement ::> 'Probability of Failure';
            end #RequirementDerivation::derive requirement ::> 'Probability of IAD per Flight Hour';
        }
    }
    package BlockTypes {
        doc /* The block type the TRAS RBDs are built from. */
        private import MissionAssumptions::*;
        part def TRASBlock :> ExponentialBlock {
            doc /* A constant-rate block for this TRAS model. It takes λ from the design part it points at and is exposed for one flight unless a usage says otherwise. */
            attribute :>> lambda = designPart.lambda;
            attribute :>> exposureTime default meanFlightTime;
            @Assumption { statement = "Every failure shows up within the flight it happens in."; }
            comment 'Why a TRAS block type?' /* Every block needs these two lines, so they're written once. */
            comment Syntax
            /* designPart.lambda reads λ through the pointer, so the number stays on the component. Each usage binds designPart to
             * its part in lineReplaceableUnits. exposureTime is a default, so a usage can still give one block a longer exposure. */
        }
    }
    package StayStowedRBD {
        doc /* The stay-stowed function. Either sleeve deploying in flight is the failure, and the two sleeves are taken as independent. */
        comment Scope
        /* Assumes a sleeve deploys once all of its locks fail to hold. Air loads that might keep it stowed aren't counted. */
        private import TRASComponents::*;
        private import BlockTypes::*;
        part def ThreeLayerHold :> ParallelStructure {
            doc /* One sleeve's three lock levels. Any one holding keeps the sleeve stowed. */
            comment 'Why a def?' /* Both sleeves reuse it, so the locks are written once. */
            part primaryLock : TRASBlock :> members {
                ref part :>> designPart : PrimaryLock = lineReplaceableUnits.primaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
                satisfy requirement foundWithinOneFlight ::> TRASRequirements::'Detect failure condition before IAD' by this;
            }
            part secondaryLock : TRASBlock :> members {
                ref part :>> designPart : SecondaryLock = lineReplaceableUnits.secondaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
                satisfy requirement foundWithinOneFlight ::> TRASRequirements::'Detect failure condition before IAD' by this;
            }
            part tertiaryLock : TRASBlock :> members {
                ref part :>> designPart : TertiaryLock = lineReplaceableUnits.tertiaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
                satisfy requirement foundWithinOneFlight ::> TRASRequirements::'Detect failure condition before IAD' by this;
            }
            @Assumption { statement = "The three lock layers fail independently."; }
            satisfy requirement hasThreeLockLevels ::> TRASRequirements::'Safety Against IAD' by this;
        }
        part def TwoLayerHold :> ParallelStructure {
            doc /* One sleeve with only the primary and secondary locks. An alternative to compare with ThreeLayerHold. */
            part primaryLock : TRASBlock :> members {
                ref part :>> designPart : PrimaryLock = lineReplaceableUnits.primaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
                satisfy requirement foundWithinOneFlight ::> TRASRequirements::'Detect failure condition before IAD' by this;
            }
            part secondaryLock : TRASBlock :> members {
                ref part :>> designPart : SecondaryLock = lineReplaceableUnits.secondaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
                satisfy requirement foundWithinOneFlight ::> TRASRequirements::'Detect failure condition before IAD' by this;
            }
            @Assumption { statement = "The two lock layers fail independently."; }
            satisfy requirement hasThreeLockLevels ::> TRASRequirements::'Safety Against IAD' by this;
        }
        part def SeriesOnlyHold :> SeriesStructure {
            doc /* One sleeve's three locks with no credit for redundancy. Any one lock failing to hold counts as the sleeve failing. */
            comment 'Why model this?' /* It's what a series roll-up of the same locks gives, so it shows what crediting the redundancy changes. */
            part primaryLock : TRASBlock :> members {
                ref part :>> designPart : PrimaryLock = lineReplaceableUnits.primaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
            }
            part secondaryLock : TRASBlock :> members {
                ref part :>> designPart : SecondaryLock = lineReplaceableUnits.secondaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
            }
            part tertiaryLock : TRASBlock :> members {
                ref part :>> designPart : TertiaryLock = lineReplaceableUnits.tertiaryLock;
                attribute :>> failureModeRatio = designPart.failToHoldRatio;
            }
        }
        part stayStowed : SeriesStructure {
            doc /* Both sleeves have to stay stowed, so the sleeves are in series. */
            part sleeveA : ThreeLayerHold :> members;
            part sleeveB : ThreeLayerHold :> members;
            attribute failureProbabilityText : ScalarValues::String = RealFunctions::ToString(failureProbability);
            attribute perFlightHourText : ScalarValues::String = RealFunctions::ToString(ProbabilityPerHour(failureProbability, exposureTime));
            comment 'Why text copies?' /* A probability this small displays as 0.0 at the default 4 decimal places. The text copies show every digit at any setting. */
            satisfy requirement meetsIADBudget ::> TRASRequirements::'Probability of IAD per Flight Hour' by this;
        }
        part stayStowedTwoLayer : SeriesStructure {
            doc /* The stay-stowed function with two lock layers on each sleeve. */
            part sleeveA : TwoLayerHold :> members;
            part sleeveB : TwoLayerHold :> members;
            attribute failureProbabilityText : ScalarValues::String = RealFunctions::ToString(failureProbability);
            attribute perFlightHourText : ScalarValues::String = RealFunctions::ToString(ProbabilityPerHour(failureProbability, exposureTime));
            satisfy requirement meetsIADBudget ::> TRASRequirements::'Probability of IAD per Flight Hour' by this;
        }
        part stayStowedSeriesOnly : SeriesStructure {
            doc /* The stay-stowed function with every lock in series. */
            part sleeveA : SeriesOnlyHold :> members;
            part sleeveB : SeriesOnlyHold :> members;
            attribute failureProbabilityText : ScalarValues::String = RealFunctions::ToString(failureProbability);
            attribute perFlightHourText : ScalarValues::String = RealFunctions::ToString(ProbabilityPerHour(failureProbability, exposureTime));
            satisfy requirement meetsIADBudget ::> TRASRequirements::'Probability of IAD per Flight Hour' by this;
        }
    }
    package TRASAnalyses {
        doc /* The analysis and verification cases run on the TRAS RBDs. */
        private import StayStowedRBD::*;
        analysis <AC1> stayStowedAnalysis : RBDAnalysis {
            doc /* Reliability, failure probability, and failure probability per flight hour of the three-layer stay-stowed RBD. */
            subject :>> rbd = stayStowed;
            attribute perFlightHourText : ScalarValues::String = RealFunctions::ToString(failureProbabilityPerHour);
        }
        verification <VC1> stayStowedVerification : RBDVerification {
            private import VerificationCases::*;
            doc /* Verifies by analysis that the three-layer stay-stowed RBD meets the IAD budget. */
            subject :>> rbd = stayStowed;
            objective obj {
                verify TRASRequirements::'Probability of IAD per Flight Hour' {
                    subject verifiedRBD = stayStowed;
                }
            }
            return :>> verdict = PassIf(obj());
            comment Syntax
            /* The objective lists what is verified, and the verdict passes if the objective holds. Same form as the verification
             * case in Dassault's Car Braking Analysis sample.
             * The subject inside verify names stayStowed directly. The requirement has its own subject called rbd, so the plain
             * name rbd would pick that one up. */
        }
        verification <VC2> seriesOnlyVerification : RBDVerification {
            private import VerificationCases::*;
            doc /* Checks by analysis whether the series-only alternative meets the IAD budget. It should fail. */
            subject :>> rbd = stayStowedSeriesOnly;
            objective obj {
                verify TRASRequirements::'Probability of IAD per Flight Hour' {
                    subject verifiedRBD = stayStowedSeriesOnly;
                }
            }
            return :>> verdict = PassIf(obj());
        }
        verification <VC3> stayStowedAgainstHandCalc : ReferenceValueCheck {
            doc /* Checks the stay-stowed failure probability against the hand-calculated value. The value is for the 1.5 h flight, so it has to be worked out again if meanFlightTime changes. */
            subject :>> rbd = stayStowed;
            in attribute :>> computed = rbd.failureProbability;
            in attribute :>> reference = 4.21871044942639E-16;
        }
        analysis <TS1> lockLayerTrade : RedundancyTradeStudy {
            doc /* Picks the stay-stowed alternative with the lowest failure probability. */
            subject :>> alternatives = (stayStowedSeriesOnly, stayStowedTwoLayer, stayStowed);
        }
    }
}
