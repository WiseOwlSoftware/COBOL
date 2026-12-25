      *>--- conformance-case
      *> id: 1985-GR-XIV_2_2_4-31-changed-terminal
      *> rules: [1985-GR-XIV.2.2.4-31, 1985-GR-XIV.2.2.5-p1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.4 GR31: "After executing the first statement
      *> referencing cd-name-1, the content of the data item referenced by
      *> data-name-3 must not be changed by the program. If this content
      *> is changed, the execution of any statement referencing cd-name-1
      *> is unsuccessful, and the data item referenced by data-name-6 is
      *> set to indicate unknown source or destination, as applicable."
      *> The portable form of 1985-GR-XIV_2_2_4-31-failing-first-statement:
      *> each CD's first statement runs and its outcome, which depends on
      *> what the MCS knows of the terminal (§1985:XIV.2.2.4 GR4), is not
      *> shown. The SYMBOLIC TERMINAL is then changed, so whatever the MCS
      *> holds the next statement is unsuccessful with the unknown status
      *> of Table 1 (§1985:XIV.2.2.5): a SEND through an input-output CD
      *> 20, a RECEIVE 21 (symbolic source unknown). Every leg can fail:
      *> an implementation that sends to or receives from the new terminal
      *> sets another status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR31CHG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       01  BUF PIC X(5).
       01  GOT PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD  IOCD FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       CD  IOCD2 FOR I-O
           MESSAGE DATE IS IO2-DATE
           MESSAGE TIME IS IO2-TIME
           SYMBOLIC TERMINAL IS IO2-TERM
           TEXT LENGTH IS IO2-LEN
           END KEY IS IO2-END
           STATUS KEY IS IO2-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "T1" TO IO-TERM.
           MOVE 5 TO IO-LEN.
           SEND IOCD FROM MSG WITH EMI.
           MOVE "T2" TO IO-TERM.
           SEND IOCD FROM MSG WITH EMI.
           DISPLAY "SEND AFTER CHANGE " IO-STAT.
           MOVE "R1" TO IO2-TERM.
           RECEIVE IOCD2 MESSAGE INTO BUF NO DATA MOVE "Y" TO GOT.
           MOVE "R2" TO IO2-TERM.
           RECEIVE IOCD2 MESSAGE INTO BUF NO DATA MOVE "Y" TO GOT.
           DISPLAY "RECEIVE AFTER CHANGE " IO2-STAT.
           STOP RUN.
