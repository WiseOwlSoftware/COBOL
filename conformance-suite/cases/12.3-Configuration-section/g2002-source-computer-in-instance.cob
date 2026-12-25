      *>--- conformance-case
      *> id: g2002-source-computer-in-instance
      *> rules: [SR-12.3.3-3, 2014-SR-12.3.2-3, 2002-SR-12.2.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-source-computer-in-instance-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.3 SR3 - "The SOURCE-COMPUTER, OBJECT-COMPUTER, and
      *> REPOSITORY paragraphs shall not be specified in a factory
      *> definition or an instance definition": the instance definition
      *> of the class has the paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. CFGCLD INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. SUITE-COMPUTER.
       END OBJECT.
       END CLASS CFGCLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGMND.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CFGMND.
