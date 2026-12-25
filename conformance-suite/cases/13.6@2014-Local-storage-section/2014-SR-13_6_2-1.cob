      *>--- conformance-case
      *> id: 2014-SR-13_6_2-1
      *> rules: [2014-SR-13.6.2-1, SR-13.6.3-1, 2002-SR-13.5.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: storage-section-in-a-method-prototype-control
      *> source-format: fixed
      *>---
      *> §2014:13.6.2 SR1 (§2023:13.6.3 SR1, §2002:13.5.2 SR1): "The
      *> local-storage section may be specified in a program definition
      *> or function definition or in a method definition contained in a
      *> class definition."
      *> The method prototype PING is contained in an interface
      *> definition.
      *> Fails if the section is accepted in every method, one of an
      *> interface among them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLSI.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM DLSI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. DLSII.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       DATA DIVISION.
<<     LOCAL-STORAGE SECTION.
       01 W PIC 9.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END METHOD PING.
       END INTERFACE DLSII.
