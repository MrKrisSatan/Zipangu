import unittest
from tools.validate import validate
from tools.reference_rules import chip,damage_percent,weather_ball,gym_ace,gym_size,WEATHERS
class DesignTests(unittest.TestCase):
    def test_manifests(self): self.assertEqual(validate(),[])
    def test_weather_chip(self):
        self.assertEqual(chip('thunderstorm',160,160,['Normal']),10)
        self.assertEqual(chip('thunderstorm',160,160,['Electric','Ground']),0)
        self.assertEqual(chip('thunderstorm',7,7,['Normal']),1)
        self.assertEqual(chip('thunderstorm',160,3,['Normal']),3)
        self.assertEqual(chip('thunderstorm',160,0,['Normal']),0)
    def test_weather_protection(self):
        for a in ['Magic Guard','Overcoat','Weatherproof']:
            self.assertEqual(chip('acid_rain',160,160,['Normal'],ability=a),0)
        self.assertEqual(chip('acid_rain',160,160,['Normal'],item='Safety Goggles'),0)
        self.assertEqual(chip('acid_rain',160,160,['Normal'],suppressed=True),0)
        self.assertEqual(chip('volcanic_ash',160,160,['Normal'],ability='Ash Absorption'),0)
    def test_snow_and_hail(self):
        self.assertEqual(chip('snow',160,160,['Normal']),0)
        self.assertEqual(chip('hail',160,160,['Normal']),10)
        self.assertEqual(chip('hail',160,160,['Ice']),0)
    def test_damage(self):
        self.assertEqual(damage_percent('extreme_sun','Water'),0)
        self.assertEqual(damage_percent('heavy_rain','Fire'),0)
        self.assertEqual(damage_percent('rain','Water'),150)
        self.assertEqual(damage_percent('rain','Water',True),100)
    def test_ball(self):
        for w in WEATHERS:
            self.assertEqual(weather_ball(w,True),('Normal',50))
            self.assertEqual(weather_ball(w)[1],50 if w=='clear' else 100)
    def test_progression(self):
        levels=[gym_ace(i,[5]) for i in range(8)]
        self.assertEqual(levels,sorted(levels)); self.assertEqual(levels[0],14); self.assertEqual(levels[-1],45)
        self.assertEqual(gym_size(0,[5]),2); self.assertEqual(gym_size(0,[100]),6)
        with self.assertRaises(ValueError): gym_ace(8,[5])
if __name__=='__main__': unittest.main()
