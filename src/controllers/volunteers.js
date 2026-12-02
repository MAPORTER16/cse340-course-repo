// Import any needed model functions
import { addVolunteer, removeVolunteer } from '../models/volunteers.js';
import { getProjectDetails } from '../models/projects.js';

// Define any controller functions

/**
 * Signs the logged-in user up to volunteer for a service project.
 * The route uses requireLogin, so req.session.user is always set here.
 */
const processVolunteerSignup = async (req, res, next) => {
    const projectId = req.params.projectId;

    // Send a 404 if no service project has this ID (same as the project details page)
    const project = await getProjectDetails(projectId);
    if (!project) {
        const err = new Error('Service Project Not Found');
        err.status = 404;
        return next(err);
    }

    const userId = req.session.user.user_id;

    try {
        await addVolunteer(userId, projectId);
        req.flash('success', `You are now volunteering for ${project.title}. Thank you!`);
    } catch (error) {
        console.error('Error signing up volunteer:', error);
        req.flash('error', 'There was an error signing you up to volunteer.');
    }

    res.redirect(`/project/${projectId}`);
};

/**
 * Removes the logged-in user as a volunteer from a service project.
 * The form can be on the project details page or the dashboard, and the user
 * is sent back to the page they came from.
 */
const processVolunteerRemoval = async (req, res, next) => {
    const projectId = req.params.projectId;

    // Send a 404 if no service project has this ID (same check as signing up)
    const project = await getProjectDetails(projectId);
    if (!project) {
        const err = new Error('Service Project Not Found');
        err.status = 404;
        return next(err);
    }

    const userId = req.session.user.user_id;

    try {
        await removeVolunteer(userId, projectId);
        req.flash('success', `You are no longer volunteering for ${project.title}.`);
    } catch (error) {
        console.error('Error removing volunteer:', error);
        req.flash('error', 'There was an error removing you as a volunteer.');
    }

    // Only the two known pages are allowed, so the form can't redirect anywhere else.
    // In Express 5, req.body is undefined when a request has no body at all.
    const returnTo = req.body?.returnTo === 'dashboard' ? '/dashboard' : `/project/${projectId}`;
    res.redirect(returnTo);
};

// Export any controller functions
export { processVolunteerSignup, processVolunteerRemoval };