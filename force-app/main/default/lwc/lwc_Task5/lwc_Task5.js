import { LightningElement, track } from 'lwc';

export default class Lwc_Task5 extends LightningElement {
  @track formDetails = {}; // Stores the input details
  @track errors = {}; // Stores the validation errors

  // Validation logic for each field
  validations = {
    name: (value) => (value.trim() !== '' ? '' : 'Name is required'),
    email: (value) => (/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/.test(value) ? '' : 'Invalid Email'),
    phone: (value) => (/^\d{10}$/.test(value.trim()) ? '' : 'Phone must be a 10-digit number'),
    registration: (value) =>
      (/^[a-zA-Z0-9]+$/.test(value.trim()) ? '' : 'Registration must be alphanumeric'),
    bio: (value) =>
      (value.trim().length >= 20 ? '' : 'Bio must be at least 20 characters long'),
    gender: () => (this.getCheckedValue('gender') ? '' : 'Gender is required'),
    interests: () =>
      this.getCheckedValues('interests').length > 0
        ? ''
        : 'At least one interest must be selected',
  };

  // Handles input change
  handleInputChange(event) {
    const { name, value, type } = event.target;

    // For radio and checkbox, handle separately
    const fieldValue = type === 'checkbox' || type === 'radio' ? '' : value.trim();
    const error = this.validations[name] ? this.validations[name](fieldValue) : '';

    // Update errors and formDetails
    this.errors = { ...this.errors, [name]: error };
    if (!error) {
      this.formDetails = {
        ...this.formDetails,
        [name]:
          name === 'gender' || name === 'interests'
            ? this.getCheckedValue(name) || this.getCheckedValues(name)
            : fieldValue,
      };
    }
  }

  // Gets the selected value for radio fields
  getCheckedValue(groupName) {
    return [...this.template.querySelectorAll(`input[name="${groupName}"]`)].find(
      (input) => input.checked
    )?.value;
  }

  // Gets the selected values for checkbox fields
  getCheckedValues(groupName) {
    return [...this.template.querySelectorAll(`input[name="${groupName}"]`)]
      .filter((input) => input.checked)
      .map((input) => input.value);
  }

  // Handles form submission
  handleSubmit() {
    // Validate all fields and show errors for all fields
    const errors = {};
    Object.keys(this.validations).forEach((field) => {
      const value =
        field === 'gender' || field === 'interests'
          ? this.getCheckedValue(field) || this.getCheckedValues(field)
          : this.formDetails[field] || '';
      const error = this.validations[field](value);
      errors[field] = error; // Collect all errors
    });

    this.errors = { ...errors };

    // Check if there are no errors
    const isValid = Object.values(this.errors).every((error) => error === '');

    if (isValid) {
      console.log('Form Submitted:', JSON.stringify(this.formDetails));
  
    } else {
      console.error('Form contains errors:', this.errors);
    }
  }
}