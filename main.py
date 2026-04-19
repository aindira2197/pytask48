class Event:
    def __init__(self):
        self.handlers = []

    def add_handler(self, handler):
        self.handlers.append(handler)

    def remove_handler(self, handler):
        self.handlers.remove(handler)

    def fire(self, *args, **kwargs):
        for handler in self.handlers:
            handler(*args, **kwargs)


class MyEvent(Event):
    pass


class MyClass:
    def __init__(self):
        self.my_event = MyEvent()

    def on_my_event(self, arg1, arg2):
        print(f"MyEvent occurred with args: {arg1}, {arg2}")


class MyOtherClass:
    def __init__(self):
        self.my_event = MyEvent()

    def on_my_event(self, arg1, arg2):
        print(f"MyOtherClass: MyEvent occurred with args: {arg1}, {arg2}")


def main():
    obj1 = MyClass()
    obj2 = MyOtherClass()

    obj1.my_event.add_handler(obj1.on_my_event)
    obj1.my_event.add_handler(obj2.on_my_event)

    obj1.my_event.fire("Hello", "World")

    obj1.my_event.remove_handler(obj2.on_my_event)

    obj1.my_event.fire("Goodbye", "World")


if __name__ == "__main__":
    main()


class EventDispatcher:
    def __init__(self):
        self.events = {}

    def add_event(self, event_name):
        self.events[event_name] = Event()

    def remove_event(self, event_name):
        if event_name in self.events:
            del self.events[event_name]

    def add_handler(self, event_name, handler):
        if event_name in self.events:
            self.events[event_name].add_handler(handler)

    def remove_handler(self, event_name, handler):
        if event_name in self.events:
            self.events[event_name].remove_handler(handler)

    def fire(self, event_name, *args, **kwargs):
        if event_name in self.events:
            self.events[event_name].fire(*args, **kwargs)


class MyApp:
    def __init__(self):
        self.dispatcher = EventDispatcher()

    def on_start(self):
        print("App started")

    def on_stop(self):
        print("App stopped")


def main2():
    app = MyApp()
    dispatcher = app.dispatcher

    dispatcher.add_event("start")
    dispatcher.add_event("stop")

    dispatcher.add_handler("start", app.on_start)
    dispatcher.add_handler("stop", app.on_stop)

    dispatcher.fire("start")
    dispatcher.fire("stop")

    dispatcher.remove_handler("start", app.on_start)

    dispatcher.fire("start")


if __name__ == "__main__":
    main2()