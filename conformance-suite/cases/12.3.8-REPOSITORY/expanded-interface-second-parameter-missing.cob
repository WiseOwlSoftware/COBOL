      *>--- conformance-case
      *> id: expanded-interface-second-parameter-missing
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7,
      *>    2002-SR-12.2.7.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: expanded-interface-second-parameter-missing-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR7: the interface that is expanded and every
      *> actual parameter "shall be defined in the same REPOSITORY
      *> paragraph" as the interface that the specifier defines.
      *> The same rule stands in §2014:12.3.7.2 SR7 and in
      *> §2002:12.2.7.2 SR7.
      *> Two actual parameters stand after USING. XIITC has a specifier
      *> in the paragraph; XIITD is a class of the compilation group
      *> and has none. Fails if only the first name after USING is
      *> looked up in the paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIITC.
       END CLASS XIITC.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIITD.
       END CLASS XIITD.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. XIBOX USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END INTERFACE XIBOX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XIITC
           INTERFACE XIBOX
<<         INTERFACE REX EXPANDS XIBOX USING XIITC XIITD.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM XIMAIN.
