      *>--- conformance-case
      *> id: pb7033_cd_names_local_85
      *> rules: [1985-SR-X.1.3.8-1, 1985-SR-X.1.3.8-L3.1, 1985-SR-X.1.3.8-L3.2, 1985-SR-X.1.3.8-L3.3, 1985-SR-X.1.3.8-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.8 p4: "The following types of user-defined words
      *> when they are declared in a Communication Section may be
      *> referenced only by statements and entries in that program which
      *> contains that section:" and the list names the condition-name,
      *> the data-name and the record-name; the first list of
      *> §1985:X.1.3.8 names the cd-name. PB7033-CD declares the
      *> cd-name CDOUT, its
      *> record CDREC (a record-name), the data-names FLAG, TL and DC
      *> and the condition-name FLAG-ON in its own Communication
      *> Section, and refers to each of them in its own statements: the
      *> condition-name in an IF, the data-names in MOVE statements and
      *> the cd-name in a SEND statement the run never reaches (the
      *> record CDREC is the record the data-names belong to). A
      *> declaration and its
      *> references in the one program stand within the scope the rule
      *> gives, so the program is legal and shows three lines.
      *> The legs fail if a reference inside the declaring program is
      *> refused, or a line is not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       01  NEVER PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05  FLAG PIC X.
               88  FLAG-ON VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "Y" TO FLAG.
           IF FLAG-ON
               DISPLAY "CD condition-name ok".
           MOVE "N" TO FLAG.
           IF NOT FLAG-ON
               DISPLAY "CD data-name ok".
           MOVE 5 TO TL.
           MOVE 1 TO DC.
           IF TL = 5 AND DC = 1
               DISPLAY "CD items ok".
           IF NEVER = "Y"
               SEND CDOUT FROM MSG.
           STOP RUN.
