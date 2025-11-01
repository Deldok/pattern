from abc import ABC, abstractmethod


def main():
    print("hello")


class AbstractRouteStratey(ABC):
    @abstractmethod
    def calculate_route(self, start, ziel):
        pass


class kuerzesteRoute(AbstractRouteStratey):
    def __init__(self):
        pass

    def calculate_route(self, start, ziel) -> float:
        dist: float = 0.0
        return dist


class schnellsteRoute(AbstractRouteStratey):
    def __init__(self):
        pass

    def calculate_route(self, start, ziel) -> float:
        dist: float = 0.0
        return dist


class schoensteRoute(AbstractRouteStratey):
    def __init__(self):
        pass

    def calculate_route(self, start, ziel) -> float:
        dist: float = 0.0
        return dist


if __name__ == '__main__':
    main()
