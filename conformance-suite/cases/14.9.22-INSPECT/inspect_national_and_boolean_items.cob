      *>--- conformance-case
      *> id: inspect_national_and_boolean_items
      *> rules: [2002-GR-14.8.21.3-3, 2014-GR-14.9.21.3-4,
      *>    GR-14.9.22.4-4, 2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR4 a: a national or boolean item is inspected
      *> as a character-string of its category. N1 holds QRQ, two of
      *> them Q; B1 holds 0100, three zeros.
      *> GR4 c: a national-edited item, a numeric item of usage national
      *> and a numeric-edited item of usage national are inspected as
      *> national characters. NE is ab/cd, one slant; NN is 121, three
      *> characters whatever the size of one of them is; NZ is two
      *> spaces and 7.
      *> §2023:14.9.22.3 SR3: SPACE is one national character when
      *> identifier-1 is national: N2 holds A, three spaces and B. ZERO
      *> is boolean when identifier-1 is boolean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N(3) VALUE N"QRQ".
       01  B1 PIC 1(4) VALUE B"0100".
       01  NE PIC NN/NN.
       01  NN PIC 9(3) USAGE NATIONAL VALUE 121.
       01  NZ PIC ZZ9 USAGE NATIONAL.
       01  N2 PIC N(5) VALUE N"A   B".
       01  C  PIC 9.
       01  CE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO C
           INSPECT N1 TALLYING C FOR ALL N"Q"
           DISPLAY "NATIONAL " WITH NO ADVANCING
           PERFORM SHOW-IT
           INSPECT B1 TALLYING C FOR ALL ZERO
           DISPLAY "BOOLEAN " WITH NO ADVANCING
           PERFORM SHOW-IT
           MOVE N"abcd" TO NE
           INSPECT NE TALLYING C FOR ALL N"/"
           DISPLAY "NATIONAL-EDITED " WITH NO ADVANCING
           PERFORM SHOW-IT
           INSPECT NN TALLYING C FOR CHARACTERS
           DISPLAY "NUMERIC " WITH NO ADVANCING
           PERFORM SHOW-IT
           MOVE 7 TO NZ
           INSPECT NZ TALLYING C FOR ALL N" "
           DISPLAY "NUMERIC-EDITED " WITH NO ADVANCING
           PERFORM SHOW-IT
           INSPECT N2 TALLYING C FOR ALL SPACE
           DISPLAY "NATIONAL SPACE " WITH NO ADVANCING
           PERFORM SHOW-IT
           STOP RUN.
       SHOW-IT.
           MOVE C TO CE
           DISPLAY CE
           MOVE 0 TO C.
