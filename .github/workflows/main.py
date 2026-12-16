from kivy.app import App
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.label import Label
from kivy.uix.button import Button

class XrayApp(App):
    def build(self):
        layout = BoxLayout(orientation='vertical', padding=20, spacing=10)
        layout.add_widget(Label(text='X-ray', font_size='24sp'))
        btn = Button(text='Run', size_hint=(1, 0.3))
        btn.bind(on_press=self.on_run)
        layout.add_widget(btn)
        return layout

    def on_run(self, instance):
        print('X-ray running...')

if __name__ == '__main__':
    XrayApp().run()
