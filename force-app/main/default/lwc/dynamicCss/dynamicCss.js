import { LightningElement } from 'lwc';

export default class DynamicCss extends LightningElement {
    percentage=10
    handleChange(event)
    {
        this.percentage=event.target.value;
    }
    get percentage(){
     return `width:${this.percentage}%`
    }
    
}