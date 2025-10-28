import numpy as np
import tensorflow as tf
from tensorflow.keras.models import load_model
from PIL import Image
from tensorflow.keras.applications.resnet50 import preprocess_input, decode_predictions
from tensorflow.keras.preprocessing import image
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.applications import ResNet152V2
import numpy as np


def checkImage():
        model = ResNet152V2(weights=None, classes=1000)  
        model.load_weights("C:/Users/DELL/Downloads/resnet152v2_weights_tf_dim_ordering_tf_kernels.h5")

        def prepare_image(image_path, target_size=(224, 224)):
            img = image.load_img(image_path, target_size=target_size)  
            img_array = image.img_to_array(img)  
            img_array = np.expand_dims(img_array, axis=0) 
            img_array = preprocess_input(img_array) 
            return img_array

        image_path = "C:/Users/DELL/Downloads/001.jpg"
        img_array = prepare_image(image_path)

        predictions = model.predict(img_array)
        decoded_predictions = decode_predictions(predictions, top=3)  
        for i, (imagenet_id, label, score) in enumerate(decoded_predictions[0]):
            print(f"{i+1}: {label} ({score:.2f})")
checkImage()