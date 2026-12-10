# Disease model validation

Source: [PlantVillage color images](https://github.com/spMohanty/PlantVillage-Dataset), commit `7f7ecc7e1eaca78107e3affe7cb5abd9427e139a`.

Trained in Teachable Machine on 10 December 2026 with 200 images per class, 50 epochs, batch size 16, learning rate 0.001. Export: floating-point TensorFlow Lite. Five separate original images per class were held out before training. For Potato healthy, only 152 original images exist in this source: 147 original and 53 mirrored images formed the 200 training examples; the five holdouts remained original and untouched.

The local holdout check used the exported LiteRT model, center square crop, 224 × 224 resize, and RGB values divided by 127.5 minus 1. The image resize in the check used Pillow bilinear interpolation, so phone results may differ slightly from Flutter's `image` package.

| Class | Correct of 5 |
| --- | ---: |
| Tomato early blight | 0 |
| Tomato late blight | 2 |
| Tomato healthy | 5 |
| Potato early blight | 4 |
| Potato late blight | 5 |
| Potato healthy | 5 |
| Corn common rust | 5 |
| Corn healthy | 5 |
| **Total** | **31/40 (77.5%)** |

Tomato early blight is a known failure in this model. Some wrong predictions were above 70% confidence, so the confidence rule is not a safety guarantee. This model is for a student demonstration and does not diagnose all crop problems. PlantVillage has plain backgrounds; real field photos need separate testing. Wheat is not included.

Own phone photos: **not tested yet**. Saad asked to build the APK first and connect the phone later. Record each phone photo's expected class, predicted class, confidence, and lighting/background conditions when that test happens.

Care text is general guidance adapted from [University of Minnesota Extension: early blight](https://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/early-blight-in-tomato-and-potato), [late blight](https://extension.umn.edu/agriculture/specialty-crops/vegetable-farming/disease-management/late-blight), and [corn common rust](https://extension.umn.edu/agriculture/crop-production/corn/common-rust-on-corn). Shop queries are sample search terms, not product or dosage recommendations. Confirm any treatment with a local expert and the product label.
