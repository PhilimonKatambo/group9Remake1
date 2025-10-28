import numpy as np
import tensorflow as tf
from tensorflow.keras.models import load_model
from PIL import Image
from tensorflow.keras.preprocessing import image
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.applications import ResNet152V2
import numpy as np

class Model:
    def __init__(self):
        self.model=load_model("C:/Users/DELL/Desktop/alldatasets/models/testingModel.h5")
        print(self.model.summary())

        label=ImageDataGenerator()
        self.labels=label.flow_from_directory(
            "C:/Users/DELL/Desktop/alldatasets/Skin_Conditions",
            class_mode='categorical'
        ).class_indices


    def feedImage(self,image):
        img=tf.image.resize(image,(224,224))
        img_array = tf.keras.preprocessing.image.img_to_array(img)

        img_array = tf.expand_dims(img_array, axis=0)

        img_array = tf.keras.applications.mobilenet_v2.preprocess_input(img_array)

        predictions = self.model.predict(img_array)

        predicted_class = np.argmax(predictions, axis=1)

        labels=self.labels

        others2=[]
        p=np.sum(predictions[0])
        for pred in predictions[0]:
            others2.append((pred/p)*100)
        
        others2=np.round(others2,2)

        for val,key in enumerate (labels):
            if val==predicted_class[0]:
                predicted_disease=key

        others={}
        i=0
        for val,key in enumerate (labels):
            others[key]=others2[i]
            i+=1   
            

        return {"predicted":predicted_disease,"position":str(predicted_class[0]),"others":others}


