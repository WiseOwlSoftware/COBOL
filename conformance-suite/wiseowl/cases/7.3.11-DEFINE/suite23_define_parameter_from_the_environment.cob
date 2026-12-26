      *>--- conformance-case
      *> id: suite23_define_parameter_from_the_environment
      *> rules: [GR-7.3.11.4-4, 2002-GR-7.2.9.3-4, 2014-GR-7.3.9.3-4,
      *>    2002-DOC-B.1-39, 2014-DOC-A.1-46, DOC-A.1-49]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.4 GR4 (§2014:7.3.9.3
      *> GR4 and §2002:7.2.9.3 GR4 the same): the value "is obtained from the operating
      *> environment by an implementor-defined method". WiseOwl COBOL's
      *> method (docs/conformance/7/DOC-A.1-49.md) is the environment
      *> variable of the compiler process that has the name in upper
      *> case. PATH is set in every compiler process, so the name is
      *> defined.
      *> Fails if the environment is not read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PENV.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE PATH AS PARAMETER
       >>IF PATH IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
