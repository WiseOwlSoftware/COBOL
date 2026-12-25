*>--- conformance-case
*> id: elementary-argument-longer-than-its-formal
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2, SR-14.8.2.1-p2, 2014-SR-14.8.1-p2,
*>    2002-SR-14.7.1-p2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: elementary_argument_of_the_length_of_its_formal
*> source-format: free
*>---
*> §2023:14.8.2.1 p2: "If both an argument and its corresponding formal parameters are elementary items, the conformance
*> rules for elementary items apply; otherwise, the conformance rules for group items apply."
*> The argument has five characters and the formal parameter three. The rules for group items allow "the same number or a
*> smaller number of bytes" (§2023:14.8.2.2 SR1), as suite14_group_formal_shorter_than_argument shows with a group on one
*> side. Both are elementary items here, and the rules for those ask for the same PICTURE clause (§2023:14.8.2.3.2).
*> Fails if the marked line is accepted in silence, as by a compiler that takes the rules for group items.
IDENTIFICATION DIVISION.
PROGRAM-ID. EALTFM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM EALTFM.
IDENTIFICATION DIVISION.
PROGRAM-ID. EALTFC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(5) VALUE "ABCDE".
PROCEDURE DIVISION.
P1.
    CALL "EALTFS" AS NESTED USING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. EALTFS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(3).
PROCEDURE DIVISION USING L.
P1.
    DISPLAY L
    GOBACK.
END PROGRAM EALTFS.
END PROGRAM EALTFC.
