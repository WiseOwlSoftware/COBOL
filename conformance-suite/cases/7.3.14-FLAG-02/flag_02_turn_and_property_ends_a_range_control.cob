      *>--- conformance-case
      *> id: flag_02_turn_and_property_ends_a_range_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of flag_02_turn_and_property_ends_a_range: the
      *> right end of the range is a data item, so the program calls no
      *> function and invokes no method, and the marked directive is not
      *> flagged (§2023:7.3.14.4 GR4 b; §2014:7.3.11.3 GR4 b).
      *> In the alphabet "c" is between "z" and "b".
       IDENTIFICATION DIVISION.
       CLASS-ID. P9833CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HIGH-END PIC X VALUE "b" PROPERTY.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS P9833CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9833C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET DOWN-ORDER IS "z" "c" "b" "a".
       REPOSITORY.
           CLASS P9833CK
           PROPERTY HIGH-END.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM-END PIC X VALUE "b".
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-PROGRAM CHECKING ON
           EVALUATE "c"
             WHEN "z" THRU ITEM-END IN DOWN-ORDER
               DISPLAY "IN"
             WHEN OTHER
               DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
       END PROGRAM P9833C.
