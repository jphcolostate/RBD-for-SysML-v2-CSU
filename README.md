# RBD for SysML v2

This is the SysML v2 model for the Master of Science project report *A SysML v2-Native Reliability Block Diagram Library Demonstrated on a Thrust Reverser Actuation System* (Jacob Harper, Colorado State University, 2026, advisor: Dr. Daniel Herber). It has a library for reliability block diagrams (RBDs), and a thrust reverser actuation system (TRAS) as the case study.

The model was built and evaluated in CATIA Magic Systems of Systems Architect (MSOSA) 2026x Refresh1 with the SysML v2 Plugin and the SysML v2 Evaluation Plugin. The report describes the design, the verification, and the limits of the library.

## Files

- `model/ReliabilityLibrary.sysml`: the library
- `model/Verification.sysml`: 20 reference cases
- `model/TRAS_Example.sysml`: the stay-stowed case study
- `model/TRAS_Deploy_Example.sysml`: a quick deploy example that is not in the report and not verified like the case study
- `model/RBD_Views.sysml`: the views, without their layouts
- `verification_files/RBD_Excel_Calcs_Verify.xlsx`: hand calculations
- `verification_files/Python_Reliability_Reference_Script.py`: recomputes the expected values to 40 digits (needs mpmath)
- `verification_files/reference_values.txt`: output of the script
- `verification_files/RBD_Evaluation_Console_2026-12-13.txt`: console text of the evaluation of 13 December 2026
- `verification_files/RBD_Report_Charts_v2.xlsx`: data and charts of two report figures
- `docs/views`: the views exported from MSOSA, and two captures of evaluation results
- `docs/example-diagrams`: four example RBDs (the arm and dispatch ones are made up and not in the model)

## How to use it

1. Open a SysML v2 project in MSOSA.
2. Import the files in `model` in the order above with File > Import From > SysML v2 Textual Notation.
3. Right-click an RBD, such as `stayStowed` in `TRAS_Example`, and choose Evaluate. The values print in the console.

To use only the library, import `ReliabilityLibrary.sysml` and add this line to your package:

```sysml
private import ReliabilityLibrary::*;
```

## Notes

- Rates are per hour, times are in hours, and probabilities are 0 to 1.
- The members of an RBD are assumed to fail independently.
- Six of the ten TRAS failure rates are engineering allocations. The results are not evidence about any real thrust reverser.
- The TRAS is adapted from [Narsinghani's 2021 Colorado State University thesis](https://hdl.handle.net/10217/234210).
- Some comments in the model were updated after it was exported from MSOSA.
- In the model text, a comment tagged `[LLM-SYNTAX]` marks notation that was written with AI assistance.

## Citation

See `CITATION.cff`.

## License

MIT. See `LICENSE`.
