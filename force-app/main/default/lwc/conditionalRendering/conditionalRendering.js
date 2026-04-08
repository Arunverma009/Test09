import { LightningElement } from 'lwc';

export default class ConditionalRendering extends LightningElement {
    isVisible = false;
    showHandler(event){
    this.isVisible = !this.isVisible;
    }
}