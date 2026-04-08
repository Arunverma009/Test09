import { LightningElement, track } from 'lwc';
import getWeatherInformation from '@salesforce/apex/WeatherAPI.getWeatherInformation';
import validcityName from '@salesforce/label/c.Valid_City_Name';
export default class WeatherAPI extends LightningElement {
    @track city = '';
    @track weather;
    @track error;

    handleCity(event) {
        this.city = event.target.value;
    }

    handleWeather() {
        console.log('city', this.city);
        getWeatherInformation({ city: this.city })
            .then(result => {
                 console.log('weather',JSON.stringify(result));
                this.weather = result;
                console.log('weather',JSON.stringify(this.weather));
                this.error = undefined;
                console.log('result', result);
            })
            .catch(error => {
                this.weather = undefined;
                this.error = validcityName ;
            });
    }
}