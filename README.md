# interms.test.multiple_views

A small integration application demonstrating how to build one TUI from
multiple independent view executables with [Interms](https://github.com/ch1c0t/interms).

The launcher uses `Interms::Manager` and `Interms::Frontend`. Each view is a
separate Crystal target and process, with its own PTY, virtual terminal screen,
input stream, and in-memory state:

- **Overview** — press `r` to increment its refresh counter.
- **Activity** — press `a` to append an event, or `c` to clear the list.
- **Details** — press `+` or `-` to change a value, or `d` to toggle details.

The views keep running while inactive. Switching back restores each view's
screen and state. The parent forwards keyboard input only to the selected view.

## Build and run

The example currently targets the Interms multi-view API branch used by its
integration test:

```sh
bundle install
shards install
bundle exec rake
./bin/interms.test.multiple_views
```

Use **Ctrl+Space**, then **n** or **p** to move between views. Use **Ctrl+Space**,
then **1**, **2**, or **3** to select a view directly. The session list is
available with **Ctrl+Space**, then **l**. Quit the parent with **Ctrl+Space**,
then **q**.

The child executables are built independently:

```sh
./bin/interms.test.multiple_views.overview
./bin/interms.test.multiple_views.activity
./bin/interms.test.multiple_views.details
```

They can be run directly in a terminal, or registered as command sessions in
another Interms application.

## Tests

```sh
crystal spec
bundle exec rspec
bundle exec rake acceptance
```

The Scen acceptance scenario starts the actual launcher in a pseudo-terminal,
checks that all three child processes start, sends input to different views,
switches between them, verifies that their independent state is retained, and
quits the parent cleanly.
