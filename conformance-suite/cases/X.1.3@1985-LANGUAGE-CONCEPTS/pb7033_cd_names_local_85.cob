      *>--- conformance-case
      *> id: pb7033_cd_names_local_85
      *> rules: [1985-SR-X.1.3.8-1, 1985-SR-X.1.3.8-L3.1, 1985-SR-X.1.3.8-L3.2, 1985-SR-X.1.3.8-L3.3, 1985-SR-X.1.3.8-p4]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it executes a message control statement against
      *>   queues, destinations or terminals that "must have been previously
      *>   defined to the message control system" (§1985:XIV.2.2.4 GR4), which
      *>   the implementor defines, so a run unit elsewhere finds none of them.
      *> §1985:X.1.3.8 p4: "The following types of user-defined words
      *> when they are declared in a Communication Section may be
      *> referenced only by statements and entries in that program
      *> which contains that section:" and the list names the
      *> condition-name, the data-name and the record-name; the first
      *> list of §1985:X.1.3.8 names the cd-name. PB7033-CD declares
      *> the cd-name CDOUT, its record CDREC (a record-name), the
      *> data-names FLAG, TL and DC and the condition-name FLAG-ON in
      *> its own Communication Section, and refers to each of them in
      *> its own statements: the condition-name in an IF, the
      *> data-names in MOVE statements and the cd-name in a SEND
      *> statement the run never reaches. Its contained program
      *> PB7033-CI declares its own record CDREC, its own data-name FLAG
      *> and its own condition-name FLAG-ON in Working-Storage: the
      *> same user-defined words stand for the contained program's own
      *> items, shown by the contained program's own lines, which a
      *> program referring to the outer names could not.
      *> The legs fail if a reference inside the declaring program is
      *> refused, the contained program's declarations clash with the
      *> outer ones, or a line is not shown.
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
           CALL "PB7033-CI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CDREC.
           05  FLAG PIC X VALUE "N".
               88  FLAG-ON VALUE "Y".
       PROCEDURE DIVISION.
       CI-PARA.
           IF FLAG-ON
               DISPLAY "CI inner on"
           ELSE
               DISPLAY "CI inner off"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB7033-CI.
       END PROGRAM PB7033-CD.
