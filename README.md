# roblox-csharp-maid

A [Maid](https://devforum.roblox.com/t/how-to-organize-your-code-with-good-coding-practices/235197#maid-9) cleanup helper, packaged as a [roblox-csharp](https://github.com/Stiexeno/roblox-csharp) plugin.

Tracks tasks — `Instance`, `RBXScriptConnection`, function callback, or nested `Maid` — and cleans them up in a single call. Useful for component lifecycle management, scoped event subscriptions, and anywhere you'd otherwise hand-roll teardown code.

## Install

From your roblox-csharp project root:

```sh
git clone https://github.com/Stiexeno/roblox-csharp-maid.git plugins/Maid
```

That's it. The compiler scans `plugins/*/manifest.json` on every build and routes `Maid` references to the bundled Luau implementation. No NuGet package, no `aftman.toml` edits, no manual Rojo mounts (the `init` scaffold's `default.project.json` already includes `Plugins: { "$path": "out/plugins" }`).

If your project pre-dates the plugin-aware scaffold, add the mount under `ReplicatedStorage`:

```json
"Plugins": { "$path": { "optional": "out/plugins" } }
```

Then re-run `roblox-csharp` and the plugin lands at `ReplicatedStorage.Plugins.Maid`.

## Usage

```csharp
public class HitFx
{
    private Maid maid;

    public void Initialize(Part part)
    {
        maid = new Maid();
        maid.GiveTask(part);                    // destroyed on cleanup
        maid.GiveTask(part.Touched.Connect(OnTouched));  // disconnected on cleanup
        maid.GiveTask(() => Logger.Log("bye")); // function fired on cleanup
    }

    public void Teardown()
    {
        maid.DoCleaning();
    }

    private void OnTouched(Part other) { /* ... */ }
}
```

## API

| Method | Behavior |
|---|---|
| `new Maid()` | Empty Maid. |
| `Maid.GiveTask(object task)` | Adds a task. Accepted kinds: `Instance` (destroyed), `RBXScriptConnection` (disconnected), function/`Action` (invoked with no args), nested `Maid` or any table with a `DoCleaning` method (recursed into). |
| `Maid.DoCleaning()` | Snapshots and clears the task list, then runs each task in insertion order. Re-entrant: a task that schedules another task during cleanup won't fire it in this pass. |
| `Maid.Destroy()` | Alias for `DoCleaning()`. Lets a `Maid` itself be added as a task to a parent `Maid`. |

## Layout

```
roblox-csharp-maid/
├── manifest.json   ← { "name": "Maid" }
├── stubs/Maid.cs   ← C# type signatures (no implementation)
└── runtime/Maid.luau ← Lua implementation
```

The C# stub gives you IntelliSense and typechecking; the Lua file is what actually runs in Roblox. The compiler swaps in a `CS.import` to the right rojo path so user code never sees the boundary.

## License

[MIT](LICENSE). Use it however.
