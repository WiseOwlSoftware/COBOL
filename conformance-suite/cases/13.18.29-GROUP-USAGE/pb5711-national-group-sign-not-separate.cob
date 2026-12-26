*>--- conformance-case
*> id: pb5711-national-group-sign-not-separate
*> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3, 2002-SR-13.16.27.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb5711-national-group-sign-not-separate-control
*> source-format: free
*>---
*> §2023:13.18.29.3 SR3 (§2014:13.18.29.2 SR3, §2002:13.16.27.2 SR3): "Any signed numeric data items shall be described with
*> the SIGN IS SEPARATE clause."
*> N has a SIGN clause, but without the SEPARATE phrase, in the group H, itself implicitly GROUP-USAGE NATIONAL. The SIGN
*> clause of the group G does not apply to N, which has its own (§2023:13.18.52.4 GR3). A compiler that asks only whether
*> a SIGN clause applies to N accepts it. (kb/Work PB5711)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5711NS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  G GROUP-USAGE NATIONAL SIGN IS TRAILING SEPARATE.
    05  H.
        10  N PIC S9(3) SIGN IS LEADING. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
