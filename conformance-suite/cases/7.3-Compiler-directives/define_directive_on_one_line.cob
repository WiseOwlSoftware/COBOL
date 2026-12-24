      *>--- conformance-case
      *> id: define_directive_on_one_line
      *> rules: [SR-7.3.3-1, 2014-SR-7.3.2-1, SR-7.3.3-2,
      *>    2014-SR-7.3.2-2, 2002-SR-7.2.2-1, 2002-SR-7.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR1 and SR2 (§2014:7.3.2, §2002:7.2.2): the
      *> directive is specified on one line and only spaces stand before
      *> it.
      *> The control of pb1360-define-directive-continued-fixed,
      *> pb1690-directive-after-program-text-fixed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLINE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST"
       >>DEFINE XX AS "ABCD"
       >>IF XX = "ABCD"
           DISPLAY "SECOND"
       >>END-IF
           STOP RUN.
