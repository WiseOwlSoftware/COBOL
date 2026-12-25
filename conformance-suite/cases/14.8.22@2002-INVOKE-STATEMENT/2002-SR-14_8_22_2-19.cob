      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-19
      *> rules: [2002-SR-14.8.22.2-19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR19: "If identifier-3 does not reference an
      *> address-identifier, identifier-3 is a receiving operand." The
      *> argument BY REFERENCE is a function-identifier, which shall not
      *> be a receiving operand (§2002:8.4.2.2.2 SR1). It is no data item
      *> of a section either, so SR9 is broken with it and the test
      *> stays unverified; the constant record of 2014 shows the rule
      *> alone (l1-invoke-byref-constant-record).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION USING RES.
           MOVE 42 TO RES
           EXIT METHOD.
       END METHOD GETVAL.
       END FACTORY.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           INVOKE CNT "GETVAL" USING BY REFERENCE
               FUNCTION NUMVAL("1")
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.
