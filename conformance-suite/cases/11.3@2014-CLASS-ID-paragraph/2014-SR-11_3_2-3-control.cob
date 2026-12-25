      *>--- conformance-case
      *> id: 2014-SR-11_3_2-3-control
      *> rules: [2002-SR-11.2.2-3, 2014-SR-11.3.2-3, SR-11.3.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_3_2-3: the second name of the
      *> INHERITS clause is that of another class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G23MK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM G23MK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G23AK.
       END CLASS G23AK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G23BK.
       END CLASS G23BK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G23CK INHERITS FROM G23AK G23BK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G23AK
           CLASS G23BK
           CLASS G23CK.
       END CLASS G23CK.
