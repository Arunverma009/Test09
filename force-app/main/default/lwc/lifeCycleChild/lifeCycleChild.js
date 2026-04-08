import { LightningElement } from 'lwc';

export default class LifeCycleChild extends LightningElement {
    constructor()
    {
        super()
        console.log('This is child constructor');
    }
    connectedCallback(){
        console.log('This is  child connected callback');
        throw new Error('Loading of child component Failed');
    }
    renderedCallback(){
        console.log('This is child renderedCallback');
    }
    disconnectedCallback(){
        alert("The child is removed");
    }
}