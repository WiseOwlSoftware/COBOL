      *>--- conformance-case
      *> id: expanded-class-second-parameter-missing
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4,
      *>    2002-SR-12.2.7.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: expanded-class-second-parameter-missing-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR4: the class that is expanded and every
      *> actual parameter "shall be defined in the same REPOSITORY
      *> paragraph" as the class that the specifier defines.
      *> The same rule stands in §2014:12.3.7.2 SR4 and in
      *> §2002:12.2.7.2 SR4.
      *> Two actual parameters stand after USING. XCITC has a specifier
      *> in the paragraph; XCITD is a class of the compilation group
      *> and has none. Fails if only the first name after USING is
      *> looked up in the paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCITC.
       END CLASS XCITC.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCITD.
       END CLASS XCITD.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCBOX USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END CLASS XCBOX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XCITC
           CLASS XCBOX
<<         CLASS REX EXPANDS XCBOX USING XCITC XCITD.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM XCMAIN.
