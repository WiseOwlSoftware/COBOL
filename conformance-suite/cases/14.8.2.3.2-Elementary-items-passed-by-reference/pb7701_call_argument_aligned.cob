*>--- conformance-case
*> id: pb7701_call_argument_aligned
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7701. The list of clauses two corresponding items shall describe alike has no ALIGNED before COBOL-2023:
      *> §2002:14.7.1.2.1 and §2002:14.7.2.2, §2014:14.8.1.2.1 and §2014:14.8.2.2; §2023:14.8.2.3.2 and §2023:14.8.3.3 names it first.
      *> So the CALL conforms though only the callee's items are ALIGNED: the argument is passed by reference (the store into L is
      *> seen in A) and the returning item is received.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701CP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) USAGE BIT VALUE B"1010".
       01 R PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7701DP" AS NESTED USING A RETURNING R
           DISPLAY "A=" A " R=" R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701DP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4) USAGE BIT ALIGNED.
       01 Q PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION USING L RETURNING Q.
           DISPLAY "L=" L
           MOVE L TO Q
           MOVE B"0110" TO L
           GOBACK.
       END PROGRAM PB7701DP.
       END PROGRAM PB7701CP.
