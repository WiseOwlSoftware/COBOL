*>--- conformance-case
*> id: pb8060_function_word_omitted_argument_exception
*> rules: [GR-8.4.3.2.4-6, 2014-GR-8.4.2.2.3-6, 2002-GR-8.4.2.2.3-5]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> "Each argument-1 is evaluated at the beginning of the evaluation of the function-identifier. If an exception
*> condition exists, no function is activated" (§2023:8.4.3.2.4 GR6a, §2014:8.4.2.2.3 GR6a, §2002:8.4.2.2.3
*> GR5a). The subscript 5 of E OCCURS 3 is EC-BOUND-SUBSCRIPT (§2023:8.4.2.3.4 GR2, §2014:8.4.1.2.3 GR2,
*> §2002:8.4.1.2.3 GR2), so NOTOUCH, which never refers to its formal, is not entered and the declarative runs,
*> with the word FUNCTION and without it.
*> An argument whose storage no rule claimed for sharing was passed by a copy evaluated only when the formal
*> was used, so the form without FUNCTION entered NOTOUCH (kb/Work PB8060).
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8060F-NOTOUCH.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
01 R PIC 9(3).
PROCEDURE DIVISION USING A RETURNING R.
   DISPLAY "ACTIVATED" MOVE 3 TO R GOBACK.
END FUNCTION PB8060F-NOTOUCH.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8060F-RC05A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION PB8060F-NOTOUCH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
  02 E PIC X(2) OCCURS 3 VALUE "ab".
01 T2.
  02 E2 PIC X(2) OCCURS 3 VALUE "ab".
01 I PIC 9 VALUE 5.
01 W PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
   USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
HP.
   DISPLAY "HANDLED" RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
   MOVE PB8060F-NOTOUCH(E(I)) TO W.
   DISPLAY "OMITTED " W.
   MOVE FUNCTION PB8060F-NOTOUCH(E2(I)) TO W.
   DISPLAY "WRITTEN " W.
   STOP RUN.
