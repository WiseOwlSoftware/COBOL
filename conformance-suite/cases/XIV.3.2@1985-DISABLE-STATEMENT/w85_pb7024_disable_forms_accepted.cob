      *>--- conformance-case
      *> id: w85_pb7024_disable_forms_accepted
      *> rules: [1985-FMT-XIV.3.2.2, 1985-SR-XIV.3.2.3-1,
      *>    1985-SR-XIV.3.2.3-2, 1985-SR-XIV.3.2.3-3,
      *>    1985-GR-XIV.3.2.1-p1, 1985-SR-XIV.3.2.3-4]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7024): every phrase of
      *> the DISABLE general format (§1985:XIV.3.2.2) is accepted,
      *> each with the kind of CD its syntax rule requires:
      *> "Cd-name-1 must reference an input CD when the INPUT phrase
      *> is specified." (SR1), "Cd-name-1 must reference an
      *> input-output CD when the I-O TERMINAL phrase is specified."
      *> (SR2), "Cd-name-1 must reference an output CD when the
      *> OUTPUT phrase is specified." (SR3). WITH KEY is written with
      *> an identifier and with a literal, KEY without WITH, and the
      *> phrase omitted: the WITH KEY phrase "is an obsolete element
      *> in Standard COBOL" (§1985:XIV.3.2.1 p1) and is still accepted
      *> at 85, and "Literal-1 or the content of the data item
      *> referenced by identifier-1 must be defined as alphanumeric."
      *> (§1985:XIV.3.2.3 SR4): the literal is nonnumeric and the
      *> identifier GOOD-KEY is PIC X(4).
      *> The DISABLE statements sit in a paragraph no statement
      *> reaches, so none is executed: the queues, sources and
      *> destinations "must have been previously defined to the
      *> message control system (MCS)" (§1985:XIV.2.2.4 GR4) by the
      *> implementor's means, and the program asks nothing of them.
      *> The syntax rules are kept or broken at compile time whether
      *> or not a statement runs, so the one line the run shows is
      *> the same under every implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7024A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GOOD-KEY PIC X(4) VALUE "PKEY".
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-S1
           SYMBOLIC SUB-QUEUE-2 IS IN-S2
           SYMBOLIC SUB-QUEUE-3 IS IN-S3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DISABLE FORMS ACCEPTED".
           STOP RUN.
       NEVER-REACHED.
           DISABLE INPUT CIN.
           DISABLE INPUT CIN WITH KEY GOOD-KEY.
           DISABLE INPUT TERMINAL CIN KEY "PKEY".
           DISABLE INPUT TERMINAL CIN.
           DISABLE I-O TERMINAL CIO.
           DISABLE I-O TERMINAL CIO WITH KEY "PKEY".
           DISABLE OUTPUT COUT.
           DISABLE OUTPUT COUT KEY GOOD-KEY.
