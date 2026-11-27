# Retrieve the Data

This guide explains how to access data offers through the DS2 Local Catalog and obtain the API endpoint and authorisation token required to retrieve data for your hackathon project.

## 1. Access the Local Catalog

1. Navigate to the **DS2 Portal** and log in using the credentials provided on the day of the hackathon.
2. Click on the **Dash** button and open the **Local Catalog** module.
3. Navigate to the **Consumer** section.
4. Select **My Acquired Assets**.

This page displays a list of all available data offers that you can retrieve data from.

![Image description](images/portal.png)

![Image description](images/acquired-assets.png)

## 2. Select a Data Offer

1. Identify the data offer you wish to use in your project.
2. Click on the **Data Offer** button to view its details.
3. Click on the **Request Access** button.

![Image description](images/request-access.png)

## 3. Initiate a Data Transfer

1. Select the **Use Saved Agreement** option.
2. Click on the **Transfer with Saved Agreement** button.
3. Once the transfer has been initiated, click on the **Fetch Data** button to obtain your API access credentials.

![Image description](images/trasnfer.png)

## 4. Retrieve Data Using the API

Once the API access credentials have been generated, navigate to the **API Access Details** section.

This section provides the following information:

- **Endpoint:** The API URL from which the data can be retrieved.
- **Authorization Token:** The token required to authenticate your API requests.

To retrieve data programmatically, you must include the provided authorization token in the `Authorization` header of your HTTP request.

![Image description](images/api.png)

### Example API Request

Using cURL:

```bash
curl -X GET "<ENDPOINT_URL>" \
  -H "Authorization: <AUTHORIZATION_TOKEN>"
```

Replace `<ENDPOINT_URL>` and `<AUTHORIZATION_TOKEN>` with the corresponding values displayed in the **API Access Details** section.

> [!IMPORTANT]
> The Authorization header is required to access the data endpoint.
> Keep your authorization token secure and do not commit it to public repositories or share it with unauthorised users.

## 5. Preview the Data

You can also click on the **Show Data** button within the Local Catalog to preview the data returned by the endpoint.

This allows you to inspect the data structure, format and content before integrating it into your hackathon project.

![Image description](images/data.png)
