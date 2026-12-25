      *>--- conformance-case
      *> id: pb810_read_46_takes_no_at_end-use-85
      *> rules: [1985-GR-VII.1.3.5-2, 1985-GR-VII.4.4.4-4, 2002-GR-9.1.12-p5]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.4.4 GR11: "If an at end condition does not occur
      *> during the execution of a READ statement, the AT END phrase
      *> is ignored"
      *> §1985:VII.4.4.4 GR12: "no valid next record has been
      *> established"
      *> A READ of an empty file takes its AT END phrase (10); the
      *> READ after it is not an at end condition but 46, so the AT
      *> END phrase is ignored and the USE procedure runs (GR10b,
      *> GR11b).
      *> Sibling of the withdrawn pb810_read_46_takes_no_at_end
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB810R46U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb810u-s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SFS.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SFS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQF.
       D1P.
           DISPLAY "DECL " SFS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT SQF CLOSE SQF
           OPEN INPUT SQF
           READ SQF AT END DISPLAY "SQF-1 AT-END " SFS
               NOT AT END DISPLAY "SQF-1 NAE " SFS END-READ
           READ SQF AT END DISPLAY "SQF-2 AT-END " SFS
               NOT AT END DISPLAY "SQF-2 NAE " SFS END-READ
           DISPLAY "UNREACHED"
           STOP RUN.
