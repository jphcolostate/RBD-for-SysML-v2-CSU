package TRAS_Deploy_Example {
    doc /* An RBD for the TRAS deploy function, as an example of another configuration. It uses the parts and failure rates in TRAS_Example. */
    private import ReliabilityLibrary::*;
    private import TRAS_Example::TRASComponents::*;
    private import TRAS_Example::BlockTypes::*;
    comment Scope
    /* This is only an example. It has no hand calculation, and no requirement or verification case uses it, so it isn't
     * verified like the stay-stowed RBD. Total MTBF and Overall System Reliability are still not checked.
     * Aircraft power and the deploy command come from outside the TRAS, so they aren't in the RBD. */
    /* [LLM-SYNTAX] PositionFeedback */
    part def PositionFeedback :> ParallelStructure {
        doc /* One sleeve's two LVDT channels. Either one is enough to read the sleeve's position. */
        part upperChannel : TRASBlock :> members {
            ref part :>> designPart : LVDTChannel = lineReplaceableUnits.lvdtChannel;
        }
        part lowerChannel : TRASBlock :> members {
            ref part :>> designPart : LVDTChannel = lineReplaceableUnits.lvdtChannel;
        }
        @Assumption { statement = "The sync shaft keeps a sleeve's two actuators in step, so one channel is enough. The two channels fail independently."; }
    }
    /* [LLM-SYNTAX] SleeveDeploy */
    part def SleeveDeploy :> SeriesStructure {
        doc /* Everything on one sleeve that has to work for it to deploy. */
        part upperActuator : TRASBlock :> members {
            ref part :>> designPart : BallScrewActuator = lineReplaceableUnits.ballScrewActuator;
        }
        part lowerActuator : TRASBlock :> members {
            ref part :>> designPart : BallScrewActuator = lineReplaceableUnits.ballScrewActuator;
        }
        part upperMotorControl : TRASBlock :> members {
            ref part :>> designPart : MotorControlUnit = lineReplaceableUnits.motorControlUnit;
        }
        part lowerMotorControl : TRASBlock :> members {
            ref part :>> designPart : MotorControlUnit = lineReplaceableUnits.motorControlUnit;
        }
        part syncShaft : TRASBlock :> members {
            ref part :>> designPart : SyncShaft = lineReplaceableUnits.syncShaft;
        }
        part primaryLockRelease : TRASBlock :> members {
            ref part :>> designPart : PrimaryLock = lineReplaceableUnits.primaryLock;
            attribute :>> failureModeRatio = designPart.failToReleaseRatio;
        }
        part secondaryLockRelease : TRASBlock :> members {
            ref part :>> designPart : SecondaryLock = lineReplaceableUnits.secondaryLock;
            attribute :>> failureModeRatio = designPart.failToReleaseRatio;
        }
        part tertiaryLockRelease : TRASBlock :> members {
            ref part :>> designPart : TertiaryLock = lineReplaceableUnits.tertiaryLock;
            attribute :>> failureModeRatio = designPart.failToReleaseRatio;
        }
        part primaryLockSwitch : TRASBlock :> members {
            ref part :>> designPart : LockPositionSwitch = lineReplaceableUnits.lockPositionSwitch;
        }
        part secondaryLockSwitch : TRASBlock :> members {
            ref part :>> designPart : LockPositionSwitch = lineReplaceableUnits.lockPositionSwitch;
        }
        part tertiaryLockSwitch : TRASBlock :> members {
            ref part :>> designPart : LockPositionSwitch = lineReplaceableUnits.lockPositionSwitch;
        }
        part positionFeedback : PositionFeedback :> members;
        @Assumption { statement = "Both actuators have to drive the sleeve, all three locks have to release, and all three lock switches have to read open."; }
        comment 'Why are the locks in series?'
        /* Any one lock keeps a sleeve stowed, so the stay-stowed RBD has the locks in parallel. To deploy, all three have to
         * release. The same three locks are in series here, each with its fail-to-release share of the rate. */
    }
    /* [LLM-SYNTAX] deploy */
    part deploy : SeriesStructure {
        doc /* Both sleeves have to deploy, and they share the system control unit and the wiring harness. */
        part controlUnit : TRASBlock :> members {
            ref part :>> designPart : SystemControlUnit = lineReplaceableUnits.systemControlUnit;
        }
        part harness : TRASBlock :> members {
            ref part :>> designPart : WiringHarness = lineReplaceableUnits.wiringHarness;
        }
        part sleeveA : SleeveDeploy :> members;
        part sleeveB : SleeveDeploy :> members;
        attribute failureProbabilityText : ScalarValues::String = RealFunctions::ToString(failureProbability);
    }
}
