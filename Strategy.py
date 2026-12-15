# STRATEGY - Calculator with interchangeable operations
# Each strategy solves the same task in a different way. The calculator
# delegates the calculation to whichever strategy the user selects.
# CHANGE FOR EXAM: Replace Add, Subtract and Multiply with pricing rules.
# For parking, a and b could be hours and hourly rate. Change execute() accordingly.

from abc import ABC, abstractmethod


# Common interface: every strategy must implement execute().
class Strategy(ABC):
    @abstractmethod
    def execute(self, a, b):
        pass


# Concrete strategies: each class contains just one algorithm.
class Add(Strategy):
    def execute(self, a, b):
        return a + b


class Subtract(Strategy):
    def execute(self, a, b):
        return a - b


class Multiply(Strategy):
    def execute(self, a, b):
        return a * b


# Context: this class stays the same even when we add new algorithms.
class Calculator:
    def __init__(self, strategy):
        self.strategy = strategy

    def set_strategy(self, strategy):
        self.strategy = strategy

    def calculate(self, a, b):
        return self.strategy.execute(a, b)


def main():
    operations = {"1": Add(), "2": Subtract(), "3": Multiply()}
    calculator = Calculator(operations["1"])

    while True:
        print("\n1 Add | 2 Subtract | 3 Multiply | 0 Exit")
        choice = input("Choice: ").strip()
        if choice == "0":
            break
        if choice not in operations:
            print("Invalid choice.")
            continue
        try:
            a = float(input("First number: "))
            b = float(input("Second number: "))
        except ValueError:
            print("Enter numbers only.")
            continue

        # Switch the algorithm while keeping the same calculator.
        calculator.set_strategy(operations[choice])
        print("Result:", calculator.calculate(a, b))


if __name__ == "__main__":
    main()
