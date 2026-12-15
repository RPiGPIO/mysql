# OBSERVER - College notice board
# Students subscribe once. When the board publishes a notice, it calls
# update() on every current subscriber. Unsubscribed students get nothing.
# CHANGE FOR EXAM: Board -> Library, Student -> Reader, notice -> book available.
# This demo prints notifications on screen.

from abc import ABC, abstractmethod


# Observer interface: the publisher only needs to know about update().
class Observer(ABC):
    @abstractmethod
    def update(self, message):
        pass


class Student(Observer):
    def __init__(self, name):
        self.name = name

    def update(self, message):
        print(f"{self.name} received: {message}")


# Publisher: store one subscriber per name for this classroom demo.
class NoticeBoard:
    def __init__(self):
        self.subscribers = {}

    def subscribe(self, student):
        key = student.name.casefold()
        if key in self.subscribers:
            print("Already subscribed.")
        else:
            self.subscribers[key] = student
            print("Subscribed.")

    def unsubscribe(self, name):
        if self.subscribers.pop(name.casefold(), None) is None:
            print("Student not found.")
        else:
            print("Unsubscribed.")

    def publish(self, message):
        if not self.subscribers:
            print("No subscribers.")
        # One event triggers an update for each student.
        for student in self.subscribers.values():
            student.update(message)


def main():
    board = NoticeBoard()
    while True:
        print("\n1 Subscribe | 2 Unsubscribe | 3 Publish notice | 0 Exit")
        choice = input("Choice: ").strip()
        if choice == "0":
            break
        if choice not in ("1", "2", "3"):
            print("Invalid choice.")
            continue
        value = input("Notice: " if choice == "3" else "Student name: ").strip()
        if not value:
            print("Please enter a value.")
        elif choice == "1":
            board.subscribe(Student(value))
        elif choice == "2":
            board.unsubscribe(value)
        else:
            board.publish(value)


if __name__ == "__main__":
    main()
