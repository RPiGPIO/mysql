# DECORATOR - Coffee with optional extras
# A decorator wraps an existing object and adds behaviour. Each layer asks
# the object inside it for its price and description, then adds its own part.
# CHANGE FOR EXAM: Coffee -> Pizza, Milk -> Cheese, Chocolate -> Olives.
# Change the labels, prices and menu. The wrapping logic stays the same.

from abc import ABC, abstractmethod


# Component: both a plain drink and a decorated drink use this interface.
class Drink(ABC):
    @abstractmethod
    def description(self):
        pass

    @abstractmethod
    def cost(self):
        pass


class Coffee(Drink):
    def description(self):
        return "Coffee"

    def cost(self):
        return 50


# Base decorator: hold the previous drink and forward its operations.
class AddOn(Drink):
    def __init__(self, drink):
        self.drink = drink

    def description(self):
        return self.drink.description()

    def cost(self):
        return self.drink.cost()


# Concrete decorators: extend what the previous layer returned.
class Milk(AddOn):
    def description(self):
        return super().description() + " + Milk"

    def cost(self):
        return super().cost() + 20


class Chocolate(AddOn):
    def description(self):
        return super().description() + " + Chocolate"

    def cost(self):
        return super().cost() + 30


def main():
    drink = Coffee()
    while True:
        print(f"\n{drink.description()} | Total: Rs {drink.cost()}")
        print("1 Add milk (+20) | 2 Add chocolate (+30) | 3 Reset | 0 Exit")
        choice = input("Choice: ").strip()
        if choice == "0":
            break
        if choice == "1":
            drink = Milk(drink)  # Wrap the current order, keeping prior extras.
        elif choice == "2":
            drink = Chocolate(drink)
        elif choice == "3":
            drink = Coffee()
        else:
            print("Invalid choice.")


if __name__ == "__main__":
    main()
