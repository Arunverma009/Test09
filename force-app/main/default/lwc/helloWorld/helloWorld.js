import { LightningElement} from 'lwc';

export default class HelloWorld extends LightningElement {

    /**Data Binding*/
    // greeting = 'World';
    // changeHandler(event) {
    // this.greeting = event.target.value;
    // }

    /**@track example*/
    //  @track address ={
    //     city:"Ghaziabad",
    //     state:"Uttar Pradesh",
    //     country:"India"
    // }
    // trackHandler(event) {
    //     this.address.city = event.target.value;
    // }
    //  address= {
    //     city:"Ghaziabad",
    //     state:"Uttar Pradesh",
    //     country:"India" 
    //  }
    //  trackHandler(event){ 
    //     this.address = {...this.address, "city":event.target.value};

    //  }
     /**Getter Example */
     users =["Michael","Dwight","Jim","Pam","Andy","Ryan","Stanley"];
     get firstUser() {
        return this.users[0];
    }
    number1 = 20;
    number2 = 10;
    get sum() {
        return this.number1 + this.number2;
    }
    get multiply(){
        return this.number1 * this.number2;
    }
    get subtract(){
        return this.number1-this.number2;
    }
    get divide(){
        return this.number1/this.number2;
    }
}