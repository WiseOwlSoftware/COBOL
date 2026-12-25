      *>--- conformance-case
      *> id: 2014-SR-13_5_2-1
      *> rules: [2014-SR-13.5.2-1, SR-13.5.3-1, 2002-SR-13.4.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: storage-section-in-a-method-prototype-control
      *> source-format: fixed
      *>---
      *> §2014:13.5.2 SR1 (§2023:13.5.3 SR1, §2002:13.4.2 SR1): "The
      *> working-storage section shall not be specified within an
      *> interface definition."
      *> The method prototype PING is contained in an interface
      *> definition.
      *> Fails if the section is refused only where the format of the
      *> interface itself has no data division.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DWSI.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM DWSI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. DWSII.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       DATA DIVISION.
<<     WORKING-STORAGE SECTION.
       01 W PIC 9.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END METHOD PING.
       END INTERFACE DWSII.
