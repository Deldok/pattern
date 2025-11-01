"""
Factory Design Pattern Beispiel
Erstellt verschiedene Fahrzeugtypen über eine Factory-Klasse
"""

from abc import ABC, abstractmethod
from typing import Dict, Type


# Produkt-Interface
class Vehicle(ABC):
    """Abstrakte Basisklasse für alle Fahrzeuge"""

    @abstractmethod
    def get_type(self) -> str:
        """Gibt den Fahrzeugtyp zurück"""
        pass

    @abstractmethod
    def start(self) -> str:
        """Startet das Fahrzeug"""
        pass

    @abstractmethod
    def stop(self) -> str:
        """Stoppt das Fahrzeug"""
        pass


# Konkrete Produkte
class Car(Vehicle):
    """Auto-Implementierung"""

    def get_type(self) -> str:
        return "Auto"

    def start(self) -> str:
        return "Auto startet mit Zündschlüssel"

    def stop(self) -> str:
        return "Auto wird mit Bremse angehalten"


class Motorcycle(Vehicle):
    """Motorrad-Implementierung"""

    def get_type(self) -> str:
        return "Motorrad"

    def start(self) -> str:
        return "Motorrad startet mit Kickstarter"

    def stop(self) -> str:
        return "Motorrad wird mit Handbremse gestoppt"


class Truck(Vehicle):
    """LKW-Implementierung"""

    def get_type(self) -> str:
        return "LKW"

    def start(self) -> str:
        return "LKW startet mit Startknopf"

    def stop(self) -> str:
        return "LKW wird mit Luftdruckbremse gestoppt"


class Bicycle(Vehicle):
    """Fahrrad-Implementierung"""

    def get_type(self) -> str:
        return "Fahrrad"

    def start(self) -> str:
        return "Fahrrad wird durch Treten gestartet"

    def stop(self) -> str:
        return "Fahrrad wird mit Felgenbremse gestoppt"


# Factory-Klasse
class VehicleFactory:
    """Factory zur Erstellung von Fahrzeugen"""

    def __init__(self):
        self._vehicles: Dict[str, Type[Vehicle]] = {
            'car': Car,
            'motorcycle': Motorcycle,
            'truck': Truck,
            'bicycle': Bicycle
        }

    def create_vehicle(self, vehicle_type: str) -> Vehicle:
        """
        Erstellt ein Fahrzeug basierend auf dem angegebenen Typ

        Args:
            vehicle_type: Der Typ des zu erstellenden Fahrzeugs

        Returns:
            Ein Vehicle-Objekt

        Raises:
            ValueError: Wenn der Fahrzeugtyp unbekannt ist
        """
        vehicle_type = vehicle_type.lower()

        if vehicle_type not in self._vehicles:
            available = ', '.join(self._vehicles.keys())
            raise ValueError(
                f"Unbekannter Fahrzeugtyp: {vehicle_type}. "
                f"Verfügbare Typen: {available}"
            )

        return self._vehicles[vehicle_type]()

    def register_vehicle(self, name: str, vehicle_class: Type[Vehicle]) -> None:
        """
        Registriert einen neuen Fahrzeugtyp in der Factory

        Args:
            name: Name des Fahrzeugtyps
            vehicle_class: Die Klasse des Fahrzeugs
        """
        self._vehicles[name.lower()] = vehicle_class

    def get_available_types(self) -> list:
        """Gibt eine Liste aller verfügbaren Fahrzeugtypen zurück"""
        return list(self._vehicles.keys())


# Beispiel-Verwendung
def main():
    print("=== Factory Pattern Demonstration ===\n")

    # Factory erstellen
    factory = VehicleFactory()

    # Verfügbare Typen anzeigen
    print(f"Verfügbare Fahrzeugtypen: {', '.join(factory.get_available_types())}\n")

    # Verschiedene Fahrzeuge erstellen
    vehicle_types = ['car', 'motorcycle', 'truck', 'bicycle']

    for vehicle_type in vehicle_types:
        print(f"--- {vehicle_type.upper()} ---")
        vehicle = factory.create_vehicle(vehicle_type)
        print(f"Typ: {vehicle.get_type()}")
        print(f"Start: {vehicle.start()}")
        print(f"Stop: {vehicle.stop()}")
        print()

    # Fehlerbehandlung demonstrieren
    print("--- Fehlerbehandlung ---")
    try:
        factory.create_vehicle('airplane')
    except ValueError as e:
        print(f"Fehler: {e}\n")

    # Dynamisches Registrieren eines neuen Fahrzeugtyps
    print("--- Neuen Typ registrieren ---")

    class ElectricScooter(Vehicle):
        def get_type(self) -> str:
            return "E-Scooter"

        def start(self) -> str:
            return "E-Scooter startet per App"

        def stop(self) -> str:
            return "E-Scooter stoppt durch Loslassen des Gashebels"

    factory.register_vehicle('escooter', ElectricScooter)
    escooter = factory.create_vehicle('escooter')
    print(f"Typ: {escooter.get_type()}")
    print(f"Start: {escooter.start()}")
    print(f"Stop: {escooter.stop()}")


if __name__ == "__main__":
    main()
