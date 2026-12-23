*>--- conformance-case
*> id: pb8075-sort-file-record-sequential
*> rules: [SR-12.4.5.2-13, SR-12.4.5.2-11, FMT-12.4.5.1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.2 SR13: "Format 4 shall be specified only for a sort-merge file." Format 4 (§2023:12.4.5.1) prints [ [ ORGANIZATION IS ]
*> SEQUENTIAL ] and no RECORD, which format 3 alone prints, and SR11 keeps format 3 from a sort-merge file. Refused. Below 2023 no
*> ORGANIZATION clause prints RECORD.
identification division.
program-id. FXC26.
environment division.
input-output section.
file-control.
    select sf assign "sw" organization is record sequential.
data division.
file section.
sd sf.
01 sr pic x(3).
procedure division.
    sort sf ascending sr input procedure i output procedure o
    stop run.
i.
    release sr from "abc".
o.
    return sf at end display "e" not at end display sr end-return.
