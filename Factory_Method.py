# FACTORY METHOD - Transport booking
# The parent class defines the booking steps. Each subclass decides which
# vehicle object to create by overriding create_vehicle().
# CHANGE FOR EXAM: For a document app, use Document, PDF and WordFile.
# Rename the creators too, and replace travel() with export().

from abc import ABC, abstractmethod


# Product interface: every vehicle supports the same operation.
class Vehicle(ABC):
    @abstractmethod
    def travel(self, destination):
        pass


# Concrete products: the objects created by the factory methods.
class Bus(Vehicle):
    def travel(self, destination):
        print(f"Bus ticket booked to {destination}.")


class Taxi(Vehicle):
    def travel(self, destination):
        print(f"Taxi reserved for {destination}.")


# Creator: book() works with any Vehicle returned by the factory method.
class Booking(ABC):
    @abstractmethod
    def create_vehicle(self):
        pass

    def book(self, destination):
        vehicle = self.create_vehicle()
        vehicle.travel(destination)


# Concrete creators: each overrides the same factory method.
class BusBooking(Booking):
    def create_vehicle(self):
        return Bus()


class TaxiBooking(Booking):
    def create_vehicle(self):
        return Taxi()


def main():
    bookings = {"1": BusBooking(), "2": TaxiBooking()}
    while True:
        print("\n1 Bus | 2 Taxi | 0 Exit")
        choice = input("Choice: ").strip()
        if choice == "0":
            break
        if choice not in bookings:
            print("Invalid choice.")
            continue
        destination = input("Destination: ").strip()
        if not destination:
            print("Enter a destination.")
            continue
        # The menu selects a creator. The creator constructs the product.
        bookings[choice].book(destination)


if __name__ == "__main__":
    main()
