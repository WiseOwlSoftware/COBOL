*>--- conformance-case
*> id: w73d2-pb1460-as-nested-own-containee-control
*> rules: [SR-8.4.6.3-2, 2002-SR-8.4.5.2-2, 2014-SR-8.4.5.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> w73d2-pb1460-as-nested-own-containee:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N1-C.
       PROCEDURE DIVISION.
           CALL "W73N1Q" AS NESTED
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N1Q IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           CALL "W73N1Q1" AS NESTED
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N1Q1.
       PROCEDURE DIVISION.
     CONTINUE
           GOBACK.
       END PROGRAM W73N1Q1.
       END PROGRAM W73N1Q.
       END PROGRAM W73N1-C.
