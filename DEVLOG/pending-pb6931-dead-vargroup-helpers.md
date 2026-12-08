## PB6931: delete three caller-less VarGroup string builders from RuntimeApi

Re-probe: `git grep` found `VarGroupRunOf`, `VarGroupWindowOf` and `VarGroupFixed` only at their definitions in `RuntimeApi.cs`; `Access.HostLandingRequireCapacity` was already deleted by PB6928. Deleted the three members (14 lines). The other `VarGroup*` builders have callers. Build 0 warnings, 0 errors.
