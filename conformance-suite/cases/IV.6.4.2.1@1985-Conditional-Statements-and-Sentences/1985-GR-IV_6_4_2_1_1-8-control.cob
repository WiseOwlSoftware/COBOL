      *>--- conformance-case
      *> id: 1985-GR-IV_6_4_2_1_1-8-control
      *> rules: [1985-GR-IV.6.4.2.1.1-8, 1985-GR-IV.6.4.2.1.1.1-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-IV_6_4_2_1_1-8 and of the two tests
      *> call-with-...-in-an-in-line-perform-85: with END-CALL the
      *> statement with each phrase is a delimited scope statement,
      *> which is an imperative statement. CALL-PARA is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLCTL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           STOP RUN.
       CALL-PARA.
           PERFORM 1 TIMES
               CALL "CLNONE" ON EXCEPTION CONTINUE
               END-CALL
               CALL "CLNONE" NOT ON EXCEPTION CONTINUE
               END-CALL
               CALL "CLNONE" ON OVERFLOW CONTINUE
               END-CALL
           END-PERFORM.
