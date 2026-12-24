      *>--- conformance-case
      *> id: pb7031_padding_character_data_name_85
      *> rules: [1985-SR-VII.2.7.3-3]
      *> accept: [85]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.7.3 SR3 (THE PADDING CHARACTER CLAUSE), the legal
      *> form: data-name-1 "must be defined in the Data Division as a
      *> one-character data item of the category alphanumeric and must
      *> not be defined in the Communication Section, the File Section,
      *> or the Report Section." PAD-CH is PIC X in the Working-Storage
      *> Section. The clause names the character that pads a block on
      *> the medium and is not part of any record
      *> (§1985:VII.2.7.4 GR1 to GR5 give its use), so the records read
      *> back are the records written: the three records ABC, DEFG and
      *> HIJKL, of 3, 4 and 5 positions in a file whose FD says RECORD
      *> IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS (§1985:VII.3.8.4
      *> GR4), each shown through the REC-LEN positions the READ sets
      *> (§1985:VII.3.8.4 GR11).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V ASSIGN TO "pb7031k.dat"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-CH.
       DATA DIVISION.
       FILE SECTION.
       FD  V
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON REC-LEN.
       01  V-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  PAD-CH PIC X VALUE "*".
       01  REC-LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT V.
           MOVE 3 TO REC-LEN.
           MOVE "ABC" TO V-REC.
           WRITE V-REC.
           MOVE 4 TO REC-LEN.
           MOVE "DEFG" TO V-REC.
           WRITE V-REC.
           MOVE 5 TO REC-LEN.
           MOVE "HIJKL" TO V-REC.
           WRITE V-REC.
           CLOSE V.
           OPEN INPUT V.
           PERFORM 3 TIMES
               READ V AT END DISPLAY "V EMPTY" END-READ
               DISPLAY "[" V-REC (1:REC-LEN) "]"
           END-PERFORM.
           CLOSE V.
           STOP RUN.
