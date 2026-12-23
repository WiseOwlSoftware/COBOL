*>--- conformance-case
*> id: pb8226-class-name-as-operand
*> rules: [2002-GR-8.4.1-p2, 2014-GR-8.4.1-p2, GR-8.4.2.1-p2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8226. A class-name as the sending operand of MOVE. The rule is "a statement shall contain a reference that uniquely
*> identifies that resource" (§2002:8.4.1, §2014:8.4.1, §2023:8.4.2.1), and the word identifies no data item. The message says
*> what the SPECIAL-NAMES paragraph declares it as, not that nothing declares it. The control is
*> pb8226_class_name_in_class_condition.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8226B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CLASS LETTERS IS "A" THRU "Z".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
PROCEDURE DIVISION.
MAIN-P.
    MOVE LETTERS TO S
    STOP RUN.
