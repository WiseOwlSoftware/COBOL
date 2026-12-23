*>--- conformance-case
*> id: pb8444_boolean_subject_length
*> rules: [GR-14.9.13.4-3, 2014-GR-14.9.12.3-3, 2002-GR-14.8.12.3-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.13.4 GR3d (§2014:14.9.12.3 GR3d, §2002:14.8.12.3 GR3d):
*> a selection subject with a boolean expression "is assigned a
*> boolean value according to the rules for evaluating boolean
*> expressions", which are those of §2023:8.8.2: the shorter operand
*> is extended with boolean zeros (rule 9) and the length is that of
*> the larger (rule 10).
*> DERIVATION. P2 is 01, so the subject is 01000 or 10100 = 11100. It
*> equals neither 00000 nor 11000 and equals 11100, however many WHEN
*> phrases compare it; an IF of the same expression agrees.
*> WHY IT CAN FAIL. A subject kept for several WHEN phrases at the
*> length of its largest data item is 11, which equals 11000
*> (kb/Work PB8444).
PROGRAM-ID. P8444M.
DATA DIVISION. WORKING-STORAGE SECTION.
01 P2 PIC 1(2) VALUE B"01".
PROCEDURE DIVISION.
    EVALUATE P2 B-OR B"10100"
      WHEN B"00000" DISPLAY "THREE WHENS: 00000"
      WHEN B"11000" DISPLAY "THREE WHENS: 11000"
      WHEN B"11100" DISPLAY "THREE WHENS: 11100"
      WHEN OTHER DISPLAY "THREE WHENS: OTHER"
    END-EVALUATE.
    EVALUATE P2 B-OR B"10100"
      WHEN B"11100" DISPLAY "ONE WHEN: 11100"
      WHEN OTHER DISPLAY "ONE WHEN: OTHER"
    END-EVALUATE.
    IF P2 B-OR B"10100" = B"11100" DISPLAY "IF: 11100"
      ELSE DISPLAY "IF: OTHER" END-IF.
    STOP RUN.
END PROGRAM P8444M.
