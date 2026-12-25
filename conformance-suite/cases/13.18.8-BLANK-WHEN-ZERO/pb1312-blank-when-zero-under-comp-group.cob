*>--- conformance-case
*> id: pb1312-blank-when-zero-under-comp-group
*> rules: [SR-13.18.8.3-2, 2014-SR-13.18.8.2-2, 2002-SR-13.16.8.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1312-blank-when-zero-under-comp-group-control
*> source-format: free
*>---
*> ISO §2023:13.18.8.3 SR2 (§2014:13.18.8.2 SR2, §2002:13.16.8.2 SR2): "The subject of the entry shall be implicitly or
*> explicitly described as usage display or usage national." The group gives B usage COMPUTATIONAL. PIC 999 describes a
*> numeric item, which that usage admits (§2023:13.18.60.3 SR3), so the clause is the fault and not the PICTURE.
*> Fails if only a USAGE clause of the entry itself is looked at.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1312B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H USAGE COMPUTATIONAL.
   05 B PIC 999 BLANK WHEN ZERO. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
