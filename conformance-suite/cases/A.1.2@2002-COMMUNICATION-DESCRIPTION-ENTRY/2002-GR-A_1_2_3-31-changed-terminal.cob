      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-31-changed-terminal
      *> rules: [2002-GR-A.1.2.3-31, 2002-GR-A.1.2.3-34]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR31: "After executing the first statement
      *> referencing cd-name-1, the content of the data item referenced by
      *> data-name-3 shall not be changed by the program. If this content
      *> is changed, the execution of any statement referencing cd-name-1
      *> is unsuccessful, and the data item referenced by data-name-6 is
      *> set to indicate unknown source or destination, as applicable."
      *> GR34: data-name-6 "indicates the status condition of the
      *> previously executed DISABLE, ENABLE, PURGE, RECEIVE, or SEND
      *> statement". The portable form of 2002-GR-A_1_2_3-31 and -34: each
      *> input-output CD's first statement runs and its outcome, which
      *> depends on what the MCS knows of the terminal (GR4), is not shown.
      *> The SYMBOLIC TERMINAL is then changed, so whatever the MCS holds
      *> the next statement is unsuccessful with the unknown status of
      *> table A.1 (§2002:A.1.2.4): a SEND through an input-output CD 20,
      *> a RECEIVE 21. The status key is set to XX before each, so a
      *> statement that does not set it shows XX (GR34). Every leg can
      *> fail: an implementation that sends to or receives from the new
      *> terminal, or leaves the status key alone, shows another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GR31C.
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
           MOVE "XX" TO IO-STAT.
           SEND IOCD FROM MSG WITH EMI.
           DISPLAY "SEND AFTER CHANGE " IO-STAT.
           MOVE "R1" TO IO2-TERM.
           RECEIVE IOCD2 MESSAGE INTO BUF NO DATA MOVE "Y" TO GOT.
           MOVE "R2" TO IO2-TERM.
           MOVE "XX" TO IO2-STAT.
           RECEIVE IOCD2 MESSAGE INTO BUF NO DATA MOVE "Y" TO GOT.
           DISPLAY "RECEIVE AFTER CHANGE " IO2-STAT.
           STOP RUN.
