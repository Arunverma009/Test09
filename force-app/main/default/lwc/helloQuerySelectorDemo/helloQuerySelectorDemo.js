import { LightningElement } from 'lwc';

export default class HelloQuerySelectorDemo extends LightningElement {
    userNames=["Arun","Jai","Heena","Joe"]

    fetchHandleDetails(event)
    {
        
      // // querySelector
      //  const ele= this.template.querySelector('h1');
      //  console.log(ele.innerText);
      //  ele.style.border="1px solid red"

      this.querySelectorAll('.name').forEach((ele)=>{
        console.log(ele.innerText);
        ele.style.border="1px solid red"
      })
    }

}