import { LightningElement } from 'lwc';

export default class LifeCycleParent extends LightningElement {
    isChildVisible = false;
    constructor()
    {
        super()
        console.log('This is parent constructor');
    }
    connectedCallback(){
        console.log('This is parent connected callback');
    }
    renderedCallback(){
        console.log('This is parent renderedCallback ');
    }
    /*name;
    handleChange(event)
    {
        this.name = event.target.value;
    }*/
    handleClick(event)
    {
        this.isChildVisible= !this.isChildVisible;
    }
    errorCallback(error,stack)
    {
        console.log('Error Message',error.message);
        console.log('Error Stack',stack);
    }

}