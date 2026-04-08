import { deleteRecord} from 'lightning/uiRecordApi';
import { LightningElement,api } from 'lwc';

export default class ImperativeDelete extends LightningElement {

    @api recordId;
    handleDelete(event)
    {
      deleteRecord(this.recordId).then(response=>
      {
        alert('This record is deleted');
      }).catch(error=>{
        alert('This record is not deleted');
      });
    }
}