---
order: 8
---
> ⚖ **DETERMINATION — a table(ALL) intrinsic argument that ranges over NO occurrence (§2023:15.3)**. §2023:15.3: "The evaluation of an ALL subscript shall result in at least one argument, otherwise the result of
> the reference to the function-identifier is undefined." Wise Owl COBOL defines the undefined case: the reference raises EC-ARGUMENT-FUNCTION (set when checking is on, so a USE procedure can take it) and ends with that condition's name whether checking is on or off, so no function ever gives a result computed from no argument. <!-- maintainers: `IntrinsicArguments.AllArgs` --> An OCCURS DEPENDING range whose data-name-1 is 0, or a dynamic-capacity table at
> capacity 0, is how a program reaches it.
