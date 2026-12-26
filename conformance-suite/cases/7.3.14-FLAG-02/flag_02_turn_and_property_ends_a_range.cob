      *>--- conformance-case
      *> id: flag_02_turn_and_property_ends_a_range
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_turn_and_property_ends_a_range_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 b (§2014:7.3.11.3 GR4 b): a TURN directive
      *> for EC-PROGRAM is flagged if the source element "calls any
      *> function" or "invokes any method".
      *> The one invocation of the program is its reference to an object
      *> property, whose get property method is invoked (§2023:8.4.3.9.4
      *> GR1), the right end of a range that the phrase IN
      *> alphabet-name-1 follows (§2023:14.9.13.2).
      *> In the alphabet "c" is between "z" and "b".
      *> The control has a data item in place of the property. Fails if
      *> the marked line is not flagged, or if that of the control is.
       IDENTIFICATION DIVISION.
       CLASS-ID. P9833AK INHERITS FROM BASE.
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
       END CLASS P9833AK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9833A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET DOWN-ORDER IS "z" "c" "b" "a".
       REPOSITORY.
           CLASS P9833AK
           PROPERTY HIGH-END.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM-END PIC X VALUE "b".
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-PROGRAM CHECKING ON
           EVALUATE "c"
             WHEN "z" THRU HIGH-END OF P9833AK IN DOWN-ORDER
               DISPLAY "IN"
             WHEN OTHER
               DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
       END PROGRAM P9833A.
