- **D-FIXED-REWRITE-SIZE — a sequential REWRITE through a record description shorter than the file's fixed record size is
  unsuccessful, status '44', at every edition** (rows `1985-GR-VII.4.5.4-10`, `1985-GR-VII.3.8.4-3`, `GR-14.9.35.4-16`; VCR row
  7.143). The record is unchanged. A description that is itself as long as the file's record, or a variable-length description in a
  fixed file (its size in the fixed form, §2023:13.18.43.4 GR8b), is rewritten.
  **2002, 2014 and 2023 are explicit.** §2002:14.8.33.3 GR16 (§2014:14.9.33.3 GR16, §2023:14.9.35.4 GR16 the same) makes the REWRITE
  unsuccessful when *"the record referenced by record-name-1 is not equal to the number of bytes in the record being replaced"*, and
  a rule for all formats sizes a record by its description (§2002:13.16.41.3 GR3, §2023:13.18.43.4 GR3: *"The size of a record is
  determined by the sum of the number of bytes in all fixed length elementary items"*).
  **1985 is this compiler's reading of a text that can be argued.** §1985:VII.4.5.4 GR10 compares *"the number of character positions
  specified in the record referenced by record-name-1"* with *"the number of character positions in the record being replaced"*. A record
  description SPECIFIES a number of positions, which may be below integer-1 (§1985:VII.3.8.3 SR1: *"No record description entry for the
  file may specify a number of character positions greater than integer-1"*), and the record replaced has integer-1 (§1985:VII.3.8.4 GR3);
  status 44 is the condition that *"the record is not the same size as the record being replaced"* (§1985:VII.1.3.5), without a limit to
  RECORD IS VARYING. The argument for '00' is §1985:II.2.1.4.1, *"All input-output operations on the file can process only this one record
  size. Fixed length records may be explicitly selected by specifying format 1 of the RECORD clause in the file description entry for the
  file regardless of the individual record descriptions."*, with §1985:VII.3.8.4 GR1, which sizes a record by its description *"If the RECORD
  clause is not specified"*: the record released would then have integer-1 positions whatever its description. It is not taken. The later
  editions carry the same sentences (§2002:E.1.1.4.1, §2014:D.2.1.4.1, §2023:D.2.2.5.1: *"Fixed-length records may be explicitly selected by
  specifying format 1 of the RECORD clause in the file description entry for the file regardless of the individual record descriptions."*)
  beside a GR16 that refuses the shorter rewrite, so the sentences do not give a short description the size of the file's record. GR1 and GR3
  size the file's records where GR10 asks for the number specified for record-name-1, and no 1985 rule gives a value to the positions
  past the description. The NIST suite rewrites no fixed-length file through a shorter description.
  **Two consequences.** (1) A file with RECORD CONTAINS 12 whose only description has 8 positions can be written and read, and no REWRITE of it
  succeeds: every one is '44'. (2) A file with no RECORD clause and descriptions of 4 and 10 positions is a fixed file of 10 (D-FRA): a record
  written through the shorter description occupies 10, so rewriting it through that same description is '44', and through the longer one '00'.
  **Mechanism:** `WriteEmitter.RewriteLengthArg` sends the description's size, which `SequentialConnector` compares with the record read.
  Witnesses, from 85: `conformance:cases/14.9.35-REWRITE/pb6966_rewrite_fixed_file_shorter_description` (RECORD CONTAINS) and
  `conformance:cases/9.1.13.7-Logic-error-condition-with-unsuccessful-completion/pb1168_rs_rewrite_size_gr16` (also a file with no RECORD
  clause, D-FRA).
