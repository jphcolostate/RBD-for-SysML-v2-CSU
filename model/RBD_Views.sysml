package RBD_Views {
    doc /* Every view in the project. Nothing imports this package. */
    view def 'Hide Comments' {
        doc /* Add to a view's types to keep named comments out of it: view <V99> 'Some View' : DS_Views::SymbolicViews::gv, 'Hide Comments'; Docs stay. */
        filter not (istype KerML::Root::Comment) or istype KerML::Root::Documentation;
        comment Syntax
        /* A doc is a kind of comment (Documentation specializes Comment in KerML), so the second half lets docs back through.
         * MSOSA applies view filters only from the Textual Editor, and a view typed by more than one view def gets all of their
         * filters. Remove 'Hide Comments' from the view's types to bring the comments back. */
    }
    view <V1> 'ReliabilityLibrary Overview' : DS_Views::SymbolicViews::gv;
    view <V2> 'ReliabilityQuantities Package' : DS_Views::SymbolicViews::gv;
    view <V3> 'ReliabilityMetadata Package' : DS_Views::SymbolicViews::gv;
    view <V4> 'Fundamental Calculations Package' : DS_Views::SymbolicViews::gv;
    view <V5> 'BlocksAndStructures Package' : DS_Views::SymbolicViews::gv;
    view <V6> 'ReliabilityRequirements Package' : DS_Views::SymbolicViews::gv;
    view <V7> 'Analyses Package' : DS_Views::SymbolicViews::gv;
    view <V8> 'Failure Rate to Verdict Flowdown' : DS_Views::SymbolicViews::gv;
    view <V9> 'TRAS Components' : DS_Views::SymbolicViews::gv;
    view <V10> 'TRAS Requirements' : DS_Views::SymbolicViews::gv;
    view <V11> 'TRAS Requirements Table' : DS_Views::TabularViews::rt {
        expose TRAS_Example::TRASRequirements::'Probability of Failure';
        expose TRAS_Example::TRASRequirements::'Probability of IAD per Flight Hour';
        expose TRAS_Example::TRASRequirements::'Safety Against IAD';
        expose TRAS_Example::TRASRequirements::'Detect failure condition before IAD';
        expose TRAS_Example::TRASRequirements::'Total MTBF';
        expose TRAS_Example::TRASRequirements::'Overall System Reliability';
        attribute :>> isHierarchical default true;
        attribute :>> isCompact default false;
        render rendering asTable :>> asTable {
            view :>> 'Declared Name' {
                attribute :>> width default 245;
            }
            view :>> 'Req ID' {
                attribute :>> width default 113;
            }
            view :>> 'Documentation Body';
        }
    }
    view <V12> 'Stay-Stowed RBD' : DS_Views::SymbolicViews::gv;
    comment 'Evaluating a view'
    /* Evaluate works out the values in this RBD and checks the requirements against them. It only runs formulas that are already in the model, and the results are not saved in it.
     *
     *  1. Each lock block reads λ from its design part in lineReplaceableUnits and multiplies it by the fail-to-hold ratio. ExponentialFailureProbability turns that rate and one flight of exposure into the lock's Pf.
     *
     *  2. A sleeve is a ParallelStructure, so ParallelFailureProbability multiplies its three locks' Pf together.
     *
     *  3. stayStowed is a SeriesStructure, so SeriesFailureProbability combines the two sleeves' Pf.
     *
     *  4. The two text copies are ToString of that Pf and of ProbabilityPerHour, which divides Pf by the exposure time.
     *
     *  5. Each satisfy hands its own part to a requirement as the subject, rbd. The requirement reads its actual value off that part and compares it with its limit. true means the comparison holds.
     *
     *  6. meetsIADBudget checks stayStowed against Probability of IAD per Flight Hour.
     *  
     * 7. hasThreeLockLevels checks each sleeve against Safety Against IAD by counting its members.
     *
     *  8. foundWithinOneFlight checks each lock against Detect failure condition before IAD by comparing its exposure time with one flight.*/
    comment 'How a failure rate becomes a verdict'
    /* One chain through the library, from a part's failure rate to a requirement result. Each step is a formula on the def named.
     *
     *  1. A design part typed by PartWithFailureRate owns λ. A block points at it with designPart, and the model that uses the library sets the block's lambda to designPart.lambda.
     *
     * 2. The block multiplies λ by its failure mode ratio. ExponentialBlock passes that rate and the exposure time to ExponentialFailureProbability, which returns the block's Pf.
     *
     * 3. A structure reads its members' Pf. ParallelStructure passes the list to ParallelFailureProbability, and SeriesStructure passes it to SeriesFailureProbability. A structure can be a member of another structure, so this step repeats up to the top.
     *
     * 4. A requirement def takes any block or structure as its subject, rbd. ProbabilityPerFlightHourRequirement calls ProbabilityPerHour on the subject's Pf and exposure time and compares the answer with its limit.
     *
     * 5. A satisfy inside the part gives true or false for that comparison. A verification case built on RBDVerification wraps the same requirement and returns pass or fail.
     */
    view <V13> 'Stay-Stowed Cases' : DS_Views::SymbolicViews::gv;
    comment 'How do the cases use the RBD?'
    /* Each case takes an RBD as its subject and uses the numbers that RBD already works out.
     *
     *  stayStowedAnalysis returns the three-layer RBD's failure probability per flight hour, and its text copy shows every digit.
     *
     * stayStowedVerification checks the three-layer RBD against Probability of IAD per Flight Hour. Its objective verifies that requirement with stayStowed as the subject, and the verdict is pass if the requirement holds.
     *
     *  seriesOnlyVerification checks the series-only alternative against the same requirement. It is there to show a fail (all in series, so any one lock failing counts as the sleeve failing).
     *
     *  stayStowedAgainstHandCalc compares the RBD's failure probability with my hand-calculated value and passes if the two agree within the relative tolerance.*/
    view <V14> 'Stay-Stowed Alternatives' : DS_Views::SymbolicViews::gv;
    view <'V4.1'> 'Aggregate Calculations Package' : DS_Views::SymbolicViews::gv;
}
