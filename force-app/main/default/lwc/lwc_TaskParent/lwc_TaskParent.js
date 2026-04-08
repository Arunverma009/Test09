import { track,LightningElement } from 'lwc';

export default class Lwc_TaskParent extends LightningElement {
    message = '';

    handleChange(event) {
        this.message = event.target.value;
    }
}