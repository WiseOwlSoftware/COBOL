      *>--- conformance-case
      *> id: w85_pb7024_send_forms_accepted
      *> rules: [1985-FMT-XIV.3.6.2, 1985-SR-XIV.3.6.3-1,
      *>    1985-SR-XIV.3.6.3-2, 1985-SR-XIV.3.6.3-3,
      *>    1985-SR-XIV.3.6.3-5, 1985-SR-XIV.2.2.3-13, 2002-FMT-A.2.6.1,
      *>    2002-SR-A.2.6.2-6, 1985-SR-XIV.3.6.3-6]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7024): the phrases of
      *> both SEND formats (§1985:XIV.3.6.2) are accepted: format 1;
      *> format 2 with and without FROM; identifier-2, ESI, EMI and
      *> EGI each with WITH written and with WITH omitted; BEFORE and
      *> AFTER ADVANCING (ADVANCING written and omitted) an integer or
      *> an identifier with LINE, LINES or neither, PAGE, and
      *> REPLACING with and without LINE; cd-name-1 an output CD and
      *> an input-output CD ("Cd-name-1 must reference an output CD
      *> or input-output CD.", §1985:XIV.3.6.3 SR1). WITH identifier-2
      *> is the one-digit unsigned item IND (SR2, "Identifier-2 must
      *> reference a one-character integer without an operational
      *> sign."); identifier-3 is the integer item N-LINES (SR3,
      *> "Identifier-3 must reference an integer data item."); and
      *> "Integer-1 or the value of the data item referenced by
      *> identifier-3 may be zero." (SR5), so ADVANCING 0 LINES is
      *> written. COUT has DESTINATION TABLE OCCURS 2 TIMES, the form
      *> of "In level 2, there is no restriction on the value of the
      *> data item referenced by data-name-1." (§1985:XIV.2.2.3
      *> SR13), and the destination count OUT-CNT is given the value
      *> 2 before the SENDs. The
      *> mnemonic-name alternative is
      *> not written: "the name is identified with a particular
      *> feature specified by the implementor" (§1985:XIV.3.6.3 SR4),
      *> through an implementor-name no portable program can name.
      *> The SEND statements sit in a paragraph no statement
      *> reaches, so none is executed: the destinations "must have
      *> been previously defined to the message control system
      *> (MCS)" by the implementor's means, and the program asks
      *> nothing of them. The format is kept at compile time whether
      *> or not a statement runs, so the one line the run shows is
      *> the same under every implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7024D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-A     PIC X(5) VALUE "HELLO".
       01  IND     PIC 9 VALUE 0.
       01  N-LINES PIC 99 VALUE 2.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SEND FORMS ACCEPTED".
           STOP RUN.
       NEVER-REACHED.
           MOVE 2 TO OUT-CNT.
           SEND COUT FROM T-A.
           SEND COUT FROM T-A WITH ESI.
           SEND COUT FROM T-A ESI.
           SEND COUT FROM T-A WITH EMI.
           SEND COUT FROM T-A EMI.
           SEND COUT FROM T-A WITH EGI.
           SEND COUT FROM T-A EGI.
           SEND COUT FROM T-A WITH IND.
           SEND COUT FROM T-A IND.
           SEND COUT WITH EMI.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING 1 LINE.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING 0 LINES.
           SEND COUT FROM T-A WITH EMI BEFORE ADVANCING 2 LINES.
           SEND COUT FROM T-A WITH EMI AFTER 3.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING N-LINES LINES.
           SEND COUT FROM T-A WITH EMI BEFORE N-LINES LINE.
           SEND COUT FROM T-A WITH EMI BEFORE ADVANCING N-LINES.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING PAGE.
           SEND COUT FROM T-A WITH EMI BEFORE PAGE.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING 2 LINES
               REPLACING LINE.
           SEND COUT FROM T-A WITH EGI BEFORE 1 REPLACING.
           SEND CIO FROM T-A.
           SEND CIO FROM T-A WITH EMI AFTER ADVANCING 1 LINE.
