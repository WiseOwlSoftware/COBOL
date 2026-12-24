      *>--- conformance-case
      *> id: pb8334_packed_bit_table_argument_by_content
      *> rules: [GR-14.8.2.2-p4, GR-8.5.1.12.2-p2, GR-14.2.3-9,
      *>    2014-GR-14.8.1.1-p4, 2014-GR-14.2.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the packing of the occurrences of a USAGE BIT
      *> table in the calling record (8.5.1.6.3) is what is tested.
      *>
      *> kb/Work PB8334: an OCCURS DEPENDING table of bit items whose
      *> occurrences share bytes, as an argument opposite a
      *> dynamic-capacity table.
      *>
      *> ISO 14.8.2.2: "For an occurs-depending group item passed by
      *> content, the length of the argument is determined by the rules
      *> of the OCCURS clause for a sending data item"; by reference
      *> "the maximum length is used". 8.5.1.12.3: the capacity is "the
      *> value of the DEPENDING operand". So each line below shows
      *> OC, by content the capacities OC OC OC, and by reference the
      *> maximum 7 of the three tables. The elements have 1, 3 and 4
      *> bits, so the length in bytes tells no count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8334C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC PIC 9.
       01 I PIC 9.
       01 G1.
          05 P1 PIC X VALUE "o".
          05 T1 PIC 1 USAGE BIT OCCURS 0 TO 7 DEPENDING ON OC.
       01 G3.
          05 P3 PIC X VALUE "o".
          05 T3 PIC 1(3) USAGE BIT OCCURS 0 TO 7 DEPENDING ON OC.
       01 G4.
          05 P4 PIC X VALUE "o".
          05 T4 PIC 1(4) USAGE BIT OCCURS 0 TO 7 DEPENDING ON OC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 0 BY 1 UNTIL I > 7
               MOVE I TO OC
               DISPLAY "OC " OC WITH NO ADVANCING
               CALL "S1" USING BY CONTENT G1
               CALL "S3" USING BY CONTENT G3
               CALL "S4" AS NESTED USING BY CONTENT G4
               DISPLAY " /" WITH NO ADVANCING
               CALL "S1" USING BY REFERENCE G1
               CALL "S3" USING BY REFERENCE G3
               CALL "S4" AS NESTED USING BY REFERENCE G4
               DISPLAY " "
           END-PERFORM.
           MOVE 3 TO OC.
           MOVE B"101" TO T3(3).
           CALL "V3" USING BY CONTENT G3.
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AP PIC X.
          05 AT1 PIC 1 USAGE BIT
             OCCURS DYNAMIC CAPACITY CA FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CA TO N.
           DISPLAY " " AP N WITH NO ADVANCING.
           GOBACK.
       END PROGRAM S1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AP PIC X.
          05 AT1 PIC 1(3) USAGE BIT
             OCCURS DYNAMIC CAPACITY CA FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CA TO N.
           DISPLAY " " AP N WITH NO ADVANCING.
           GOBACK.
       END PROGRAM S3.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 A.
          05 AP PIC X.
          05 AT1 PIC 1(4) USAGE BIT
             OCCURS DYNAMIC CAPACITY CA FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           MOVE CA TO N.
           DISPLAY " " AP N WITH NO ADVANCING.
           GOBACK.
       END PROGRAM S4.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. V3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A.
          05 AP PIC X.
          05 AT1 PIC 1(3) USAGE BIT
             OCCURS DYNAMIC CAPACITY CA FROM 0 TO 9.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           DISPLAY "V3 " AT1(CA).
           GOBACK.
       END PROGRAM V3.

       END PROGRAM PB8334C.
