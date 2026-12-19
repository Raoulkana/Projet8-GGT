declare module "@salesforce/apex/TaskManager.createTask" {
  export default function createTask(param: {whatId: any, subject: any, activityDate: any, status: any, priority: any}): Promise<any>;
}
declare module "@salesforce/apex/TaskManager.updateTask" {
  export default function updateTask(param: {taskId: any, subject: any, activityDate: any, status: any, priority: any}): Promise<any>;
}
declare module "@salesforce/apex/TaskManager.deleteTask" {
  export default function deleteTask(param: {taskId: any}): Promise<any>;
}
declare module "@salesforce/apex/TaskManager.getTaskById" {
  export default function getTaskById(param: {taskId: any}): Promise<any>;
}
declare module "@salesforce/apex/TaskManager.getTasksByWhatId" {
  export default function getTasksByWhatId(param: {whatId: any}): Promise<any>;
}
