# Disease model validation

Source: [PlantVillage color images](https://github.com/spMohanty/PlantVillage-Dataset), commit `7f7ecc7e1eaca78107e3affe7cb5abd9427e139a`.

Trained in Teachable Machine on 10 December 2026 with 200 images per class, 50 epochs, batch size 16, learning rate 0.001. Export: floating-point TensorFlow Lite. Five separate original images per class were held out before training. For Potato healthy, only 152 original images exist in this source: 147 original and 53 mirrored images formed the 200 training examples; the five holdouts remained original and untouched.

The local holdout check used the exported LiteRT model, center square crop, 224 × 224 resize, and RGB values divided by 127.5 minus 1. The image resize in the check used Pillow bilinear interpolation, so phone results may differ slightly from Flutter's `image` package.

| Class | Correct of 5 |
| --- | ---: |
| Tomato early blight | 4 |
| Tomato late blight | 3 |
| Tomato healthy | 5 |
| Potato early blight | 4 |
| Potato late blight | 5 |
| Potato healthy | 5 |
| Corn common rust | 5 |
| Corn healthy | 5 |
| **Total** | **36/40 (90%)** |

The first exported label order was reversed for tomato early and late blight. A diagnostic check of 50 further unused images from each class showed 48/50 early-blight images called late blight and 43/50 late-blight images called early blight. Swapping the first two lines in `labels.txt` corrected the output mapping. After correction, the same diagnostic images scored 48/50 early blight and 43/50 late blight. The 36/40 result above is a post-correction check; the label correction was informed by those images, so it is not a fresh independent final estimate.

A separate post-correction check used another 50 original images from each tomato class, excluding training, the five reserved holdouts, and the diagnostic images. It scored **48/50 tomato early blight** and **47/50 tomato late blight**. These images were selected after the label correction and were not used to choose it.

One tomato early-blight holdout is still classified as healthy with high confidence, including on Saad's Android phone. The 70% confidence rule is not a safety guarantee. This model is for a student demonstration and does not diagnose all crop problems. PlantVillage has plain backgrounds; real field photos need separate testing. Wheat is not included.

Android phone test on 11 December 2026, RMX3834, initial APK before the label correction: tomato early-blight holdout `000.jpg` was wrongly shown as healthy at 100%; corn common-rust holdout `000.jpg` was correctly shown as common rust at 100%. The gallery picker, model loading, result text, and sample shop/expert navigation worked. The camera opened and returned without taking a photo. A fresh photo of a real leaf was **not tested** because no leaf was available. Record the crop, expected condition, predicted class, confidence, and lighting/background conditions when one becomes available.

Corrected debug APK phone retest on 11 December 2026: tomato late-blight holdout `002.jpg` was correctly shown as tomato late blight at 100%. The phone retest stopped before selecting tomato early-blight holdout `001.jpg`; its corrected on-device result remains unverified.

Care text is general guidance adapted from [University of Minnesota Extension: early blight](https://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/early-blight-in-tomato-and-potato), [late blight](https://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/late-blight), and [corn common rust](https://extension.umn.edu/agriculture/crop-production/corn/common-rust-on-corn). Shop queries are sample search terms, not product or dosage recommendations. Confirm any treatment with a local expert and the product label.
