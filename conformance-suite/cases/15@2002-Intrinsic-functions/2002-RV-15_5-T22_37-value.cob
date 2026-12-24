      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_37-value
      *> rules: [2002-RV-15.5-T22.37, 2014-RV-15.6-T22.43]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 37 and §2002:15.42.3 RV2: LOCALE-TIME
      *> returns the time argument-1 specifies, hours, minutes and seconds,
      *> in the locale's format. The format is the locale's, so only the
      *> minute and second digits of each argument are asserted (104758 and
      *> 104812). A function that returned a fixed or blank string fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6LTIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 PIC X(6) VALUE "104758".
       01 T2 PIC X(6) VALUE "104812".
       01 R  PIC X(60).
       01 C  PIC 9(3).
       01 CE PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME(T1) TO R
           MOVE 0 TO C
           INSPECT R TALLYING C FOR ALL "47" ALL "58"
           MOVE C TO CE
           DISPLAY "T1 MIN47 SEC58:" CE
           MOVE FUNCTION LOCALE-TIME(T2) TO R
           MOVE 0 TO C
           INSPECT R TALLYING C FOR ALL "48" ALL "12"
           MOVE C TO CE
           DISPLAY "T2 MIN48 SEC12:" CE
           STOP RUN.
