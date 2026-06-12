# roblox-csharp-maid

Maid cleanup helper for [roblox-csharp](https://github.com/Stiexeno/roblox-csharp): collect cleanup tasks, dispose them all in one call.

## Install

```sh
roblox-csharp plugin add Stiexeno/roblox-csharp-maid
```

Pure library — no bootstrap, no transpiler extension. The runtime mounts at `ReplicatedStorage.Plugins.Maid`; the C# stub (`stubs/Maid.cs`) gives you the typed surface and the compiler routes `new Maid()` to the Luau implementation.

Requires a roblox-csharp version with plugin loading (`roblox-csharp plugin add`).

## Usage

```csharp
public class HitFx
{
    private Maid maid;

    public void Initialize(Part part)
    {
        maid = new Maid();
        maid.GiveTask(part);                             // destroyed on cleanup
        maid.GiveTask(part.Touched.Connect(OnTouched));  // disconnected on cleanup
        maid.GiveTask(() => Logger.Log("bye"));          // invoked on cleanup

        maid["highlight"] = MakeHighlight(part);         // keyed slot
        maid["highlight"] = MakeHighlight(part);         // replaces: old one is cleaned now
        maid["highlight"] = null;                        // cleans and clears the slot
    }

    public void Teardown()
    {
        maid.DoCleaning();
    }

    private void OnTouched(Part other) { }
}
```

## API

| Method | Behavior |
|---|---|
| `new Maid()` | Empty Maid. |
| `GiveTask(object task)` | Appends a task. Throws immediately on `null` or unsupported types. |
| `maid[key] = task` | Keyed slot. Replacing a key cleans the old task right away; assigning `null` cleans and clears the slot. Reading returns the current task or `null`. |
| `DoCleaning()` | Snapshots and clears the task list, then runs each task in insertion order. Each task is error-isolated: a throwing task `warn`s and the rest still run. |
| `Destroy()` | Alias for `DoCleaning()`, so a Maid can be given to a parent Maid. |

## Supported task types

| Task | Cleanup action |
|---|---|
| `RBXScriptConnection` | `:Disconnect()` |
| `Instance` | `:Destroy()` |
| function / `Action` | called with no args |
| thread / coroutine | `task.cancel()` |
| table with `DoCleaning` (e.g. nested `Maid`) | `:DoCleaning()` |
| table with `Destroy` (disposables) | `:Destroy()` |
| table with `Disconnect` (signal connections) | `:Disconnect()` |

Table methods are tried in that priority order. Anything else is rejected at `GiveTask`/assignment time with an error.

## Notes

- `DoCleaning` snapshots first, so tasks added during cleanup fire on the *next* cleaning, not the current one. The Maid stays usable after cleaning.
- Keyed tasks clean in insertion order alongside `GiveTask` tasks; replacing a key keeps its original position.
- `Maid` carries the standard class scaffold (`.new` → `:constructor`), so subclassing it in C# is safe.

## License

[MIT](LICENSE).
