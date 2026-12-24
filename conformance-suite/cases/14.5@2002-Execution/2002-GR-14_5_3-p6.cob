      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p6
      *> rules: [2002-GR-14.5.3-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3: "the term 'next executable statement' is used
      *> to refer to the next COBOL statement to which control is
      *> transferred according to the rules above and the rules
      *> associated with each language element." The CONTINUE that
      *> ends PARA-A is followed by different next executable
      *> statements. When PARA-A is the range of a PERFORM, rule 1
      *> returns control to the PERFORM: the first time to its next
      *> iteration, the second time to the statement after it. When
      *> control falls into PARA-A, the next executable statement is
      *> the first one of PARA-B. A compiler that takes the next
      *> statement in the source every time prints B before AFTER
      *> PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEXTEXEC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PARA-A 2 TIMES
           DISPLAY "AFTER PERFORM".
       PARA-A.
           DISPLAY "A"
           CONTINUE.
       PARA-B.
           DISPLAY "B"
           STOP RUN.
