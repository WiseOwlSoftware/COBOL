      *>--- conformance-case
      *> id: rw85-value-of-edited-and-justified-items
      *> rules: [1985-GR-XIII.3.22.4-1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> The item of column 15 is alphabetic, with a nonnumeric literal,
      *> which b. allows; it is aligned at the left of its three columns.
      *> §1985:XIII.3.22.4 GR1 b.: the literal of an edited item is
      *> aligned "as if the data item had been described as
      *> alphanumeric", and "Editing characters in the PICTURE clause
      *> are included in determining the size of the data item but have
      *> no effect on initialization"; c.: "Initialization is not
      *> affected by any BLANK WHEN ZERO or JUSTIFIED clause". So the
      *> literals "A B" and " 7" are printed as they are written, and
      *> AB is at the left of its five columns. Fails if the literal of
      *> the XBX item is edited (A and two spaces), or if JUSTIFIED
      *> moves AB to the right.
      *> The item of column 19 is numeric edited, PIC ZZ9, and its
      *> literal "007" is printed as it is written: editing the number
      *> 7 would give two spaces and 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AB02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AB02.TXT".
           SELECT CHK ASSIGN TO "SE85AB02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-END  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE ZERO.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XBX VALUE "A B".
           02  COLUMN 4 PIC X VALUE "/".
           02  COLUMN 5 PIC ZZ9 VALUE "  7".
           02  COLUMN 8 PIC X VALUE "/".
           02  COLUMN 9 PIC X(5) JUSTIFIED VALUE "AB".
           02  COLUMN 14 PIC X VALUE "/".
           02  COLUMN 15 PIC A(3) VALUE "AB".
           02  COLUMN 18 PIC X VALUE "/".
           02  COLUMN 19 PIC ZZ9 VALUE "007".
           02  COLUMN 22 PIC X VALUE "/".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       TAKE-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE (1:22) "]"
           END-IF.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-END
                   NOT AT END PERFORM TAKE-CHARACTER
               END-READ
           END-PERFORM.
           CLOSE CHK.
       TAKE-CHARACTER.
           IF CHK-REC = SYM-LF
               PERFORM TAKE-LINE
               MOVE SPACES TO WS-LINE
               MOVE ZERO TO WS-I
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
