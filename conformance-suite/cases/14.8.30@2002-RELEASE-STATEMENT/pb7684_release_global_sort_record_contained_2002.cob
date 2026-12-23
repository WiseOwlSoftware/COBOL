      *>--- conformance-case
      *> id: pb7684_release_global_sort_record_contained_2002
      *> rules: [2002-SR-14.8.30.2-1, 2002-SR-13.16.25.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7684 - a contained program that the input procedure
      *> CALLs releases the containing program's sort record, whose
      *> record-name is GLOBAL. THE RULES:
      *>   §2002:14.8.30.2 SR1 (§2023:14.9.32.3 SR1) "Record-name-1
      *>     shall be the name of a logical record in a sort-merge file
      *>     description entry and it may be qualified": SR is one.
      *>   §2002:13.16.25.2 SR1 b) lets a level-1 entry of the file
      *>     section be GLOBAL, so SR is a name of RGIN and RGDEEP.
      *>   §2002:13.16.25.2 SR3 (§2023:13.18.27.3 SR3) "If the GLOBAL
      *>     clause is not specified in the file description entry of a
      *>     containing program, the file shall not be referenced
      *>     directly or indirectly by any input-output statements in
      *>     any contained program": RELEASE is no input-output
      *>     statement, and the SD general format has no GLOBAL clause.
      *> The legs, each of which fails if its RELEASE is refused or
      *> reaches another file: RGIN releases B02 and, by the FROM
      *> phrase, C03; RGDEEP, contained in RGIN, releases A01; the
      *> containing program releases D04. SL is not GLOBAL: the RECORD
      *> clause of SF names it, and each record is released with the
      *> size it holds, 5 in the contained programs and 3 in the
      *> containing one, which RETURN stores back in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7684D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB7684D.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS
               DEPENDING ON SL.
       01  SR GLOBAL.
           05 SK PIC X(3).
           05 SX PIC X(2).
       WORKING-STORAGE SECTION.
       01  SL-G.
           05 SL PIC 9 VALUE 5.
       01  SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       M-P.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           CALL "RGIN"
           MOVE 3 TO SL
           MOVE "D04" TO SK
           RELEASE SR.
       OUT-P.
           PERFORM UNTIL SW = "Y"
               RETURN SF AT END MOVE "Y" TO SW
                   NOT AT END DISPLAY SK " " SL-G
               END-RETURN
           END-PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "C03yy".
       PROCEDURE DIVISION.
           MOVE "B02xx" TO SR
           RELEASE SR
           RELEASE SR FROM W
           CALL "RGDEEP"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGDEEP.
       PROCEDURE DIVISION.
           MOVE "A01zz" TO SR
           RELEASE SR
           GOBACK.
       END PROGRAM RGDEEP.
       END PROGRAM RGIN.
       END PROGRAM PB7684D.
