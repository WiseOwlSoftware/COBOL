      *>--- conformance-case
      *> id: 2014-SR-11_3_2-2-control
      *> rules: [2002-SR-11.2.2-2, 2014-SR-11.3.2-2, SR-11.3.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_3_2-2: the REPOSITORY paragraph
      *> specifies both classes of the INHERITS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G22MK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM G22MK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22AK.
       END CLASS G22AK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22BK.
       END CLASS G22BK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22CK INHERITS FROM G22AK G22BK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G22AK
           CLASS G22BK.
       END CLASS G22CK.
