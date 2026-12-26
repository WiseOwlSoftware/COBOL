*>--- conformance-case
*> id: fmt_14_9_43_2_sender_groups_and_optional_words
*> rules: [FMT-14.9.43.2, 2002-FMT-14.8.39.1, 2014-FMT-14.9.39.1,
*>    GR-14.9.43.4-8, 2002-GR-14.8.39.3-3, 2014-GR-14.9.39.3-3,
*>    GR-14.9.43.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> 2023:14.9.43.2 (2014:14.9.39.1; 2002:14.8.39.1): several sending operands before one DELIMITED BY, a second group without the
      *> phrase, the optional words BY, WITH and ON left out, and the POINTER phrase.
      *> "A*B", "C*D" and "E*F" up to "*" give A, C and E; "G" is sent whole: ACEG from position 2, and the pointer is 6. Then
      *> the pointer is 9 for an item of 8 positions: the overflow condition, and nothing is transferred.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMT14943.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(8) VALUE ALL "-".
       01 P PIC 9 VALUE 2.
       01 S PIC X(3) VALUE "E*F".
       PROCEDURE DIVISION.
           STRING "A*B" "C*D" S DELIMITED "*" "G" INTO R POINTER P
               OVERFLOW DISPLAY "OV"
               NOT OVERFLOW DISPLAY "FITS"
           END-STRING
           DISPLAY R " " P (1:1)
           MOVE 9 TO P
           STRING "XY" DELIMITED BY SIZE INTO R WITH POINTER P
               ON OVERFLOW DISPLAY "OV"
           END-STRING
           DISPLAY R " " P (1:1)
           STOP RUN.
