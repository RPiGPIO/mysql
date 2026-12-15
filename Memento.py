# MEMENTO - Drawing canvas with Undo
# A memento is a saved copy of an object's state. Undo restores an older copy.
# The canvas knows what to save. History only stores and returns snapshots.
# CHANGE FOR EXAM: For a text editor, store lines instead of shape names.

from dataclasses import dataclass


# Memento: a frozen snapshot. A tuple keeps old shapes safe from later edits.
@dataclass(frozen=True)
class Snapshot:
    shapes: tuple


# Originator: owns the current drawing and can save or restore it.
class Canvas:
    def __init__(self):
        self.shapes = []

    def add_shape(self, shape):
        self.shapes.append(shape)

    def save(self):
        return Snapshot(tuple(self.shapes))

    def restore(self, snapshot):
        self.shapes = list(snapshot.shapes)

    def show(self):
        print("Canvas:", ", ".join(self.shapes) or "Empty")


# Caretaker: keep the empty canvas so even the first addition can be undone.
class History:
    def __init__(self, canvas):
        self.snapshots = [canvas.save()]

    def record(self, canvas):
        self.snapshots.append(canvas.save())

    def undo(self, canvas):
        if len(self.snapshots) == 1:
            print("Nothing to undo.")
            return
        self.snapshots.pop()                 # Discard the current state.
        canvas.restore(self.snapshots[-1])   # Restore the previous state.


def main():
    canvas = Canvas()
    history = History(canvas)
    shapes = {"1": "Circle", "2": "Rectangle", "3": "Triangle"}

    while True:
        print("\n1 Circle | 2 Rectangle | 3 Triangle | 4 View | 5 Undo | 0 Exit")
        choice = input("Choice: ").strip()
        if choice == "0":
            break
        if choice in shapes:
            canvas.add_shape(shapes[choice])
            history.record(canvas)  # Save only after a change.
        elif choice == "5":
            history.undo(canvas)
        elif choice != "4":
            print("Invalid choice.")
            continue
        canvas.show()


if __name__ == "__main__":
    main()
